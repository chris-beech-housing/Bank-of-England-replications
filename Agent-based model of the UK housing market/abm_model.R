## ---- Agent-based model of the UK housing market: the model ----
##
## Part of an R port of the agent-based model of the UK housing market written by the Institute for New Economic
## Thinking at the University of Oxford with the Bank of England (github.com/INET-Complexity/housing-model, MIT
## licence, commit 4e89f5e), in the version of Carro, Hinterschweiger, Uluc and Farmer (2022), Bank of England Staff
## Working Paper No. 976. Comments name the Java method each function ports, and say where the port departs from it.
##
## A model is an environment holding its state as plain vectors, one per field of households (hh_), houses (ho_),
## payment agreements (ag_: mortgages and tenancies), sale offers (so_) and rental offers (ro_), each indexed by id,
## plus small environments for market statistics (ss, rs), the bank (bk) and credit statistics (cs). The functions in
## abm_methods are copied into each model with the model as their enclosure, and change its state in place with <<-.
## This is base R by necessity: the tidyverse has no mutable state, and any other way of writing into a vector inside
## a function copies the whole vector at each write. Loops are used where the Java code is sequential, that is, where
## each step changes the state that the next one sees.
##
## The Java households step one after another, in order of birth; here each phase of their step runs for all of them
## at once. Households interact during their step in three ways, all reproduced: a landlord stepping before its tenant
## still sees this month's rent as due, a tenant whose tenancy ends before its landlord's step leaves the house on the
## rental market for the landlord to consider selling, and the soft LTI limit is first come, first served.

abm_methods <- new.env()

sigma <- function(x) 1 / (1 + exp(-x))

## Sum x by integer group g into a vector of length n
sum_by <- function(x, g, n) {
  out <- numeric(n)
  if (length(x)) {
    s <- rowsum(x, g)
    out[as.integer(rownames(s))] <- s[, 1]
  }
  out
}

## PriorityQueue2D.peek: each bid's best offer among the "uncovered" offers, those strictly better on y than every
## cheaper offer, taking the dearest uncovered offer the bid can afford. `xy` orders the offers by price, then
## descending y, then record id.
staircase_match <- function(price, y, xy, bid_price) {
  ys <- y[xy]
  uncovered <- xy[ys > c(-Inf, cummax(ys)[-length(ys)])]
  pos <- findInterval(bid_price, price[uncovered])
  if_else(pos > 0L, uncovered[pmax(pos, 1L)], NA_integer_)
}

## A market's bids for the month, empty (typed, so that logical flags stay logical as bids are appended)
empty_bids <- function() list(hh = integer(), price = numeric(), btl = logical(), ddp = numeric(), rid = integer())

## HousingMarketStats.housePriceAppreciation: annualised growth between the latest quarter and the quarter `years`
## years before
hpa <- function(rec, years) {
  n <- length(rec)
  (sum(rec[n - 0:2]) / sum(rec[n - 12 * years - 0:2]))^(1 / years) - 1
}

## ---- The model's state ----

## Columns of one entity, pre-allocated; defaults fill new rows
add_columns <- function(m, prefix, cap, defaults) {
  m[[str_c(prefix, "_defaults")]] <- defaults
  m[[str_c(prefix, "_cap")]] <- cap
  m[[str_c(prefix, "_count")]] <- 0L
  iwalk(defaults, \(d, f) m[[str_c(prefix, "_", f)]] <- rep(d, cap))
}

## A market-statistics environment (HousingMarketStats.init, RentalMarketStats.init)
new_market_stats <- function(cfg, ref, rental) {
  st <- new.env(parent = emptyenv())
  q <- cfg$N_QUALITIES
  st$ref <- ref
  st$exp_q <- ref
  st$exp_mom_q <- numeric(q)
  st$exp_mom <- 0
  st$exp_av <- mean(ref)
  st$hpi <- 1
  st$hpi_rec <- rep(1, cfg$HPI_RECORD_LENGTH)
  st$hpa1 <- 0
  st$hpa_lt <- 0
  st$nsales <- numeric(cfg$ROLLING_WINDOW_SIZE_FOR_CORE_INDICATORS)
  st$idx <- 1L
  st$n_q <- integer(q)
  st$sum_price_q <- numeric(q)
  st$sum_mom_q <- numeric(q)
  st$sum_price <- 0
  st$sum_ref <- 0
  st$sum_mom <- 0
  st$n_ftb <- 0
  st$n_btl <- 0
  if (rental) {
    st$occ_q <- rep(1, q)
    st$flow_q <- rep(cfg$RENT_GROSS_YIELD, q)
    st$flow <- cfg$RENT_GROSS_YIELD
    st$exp_flow <- cfg$RENT_GROSS_YIELD
  }
  st
}

## A new model: empty, as Model.init leaves it, ready for its first step
new_abm <- function(cfg, dat) {
  m <- new.env(parent = globalenv())
  m$self <- m
  m$cfg <- cfg
  m$dat <- dat
  m$Q <- cfg$N_QUALITIES
  m$t <- 0L
  m$rid <- 0L # HousingMarketRecord ids, shared by bids and offers
  m$record_from <- 0L
  add_columns(m, "hh", 20000L, list(
    alive = FALSE, age = NA_real_, pct = NA_real_, pts = NA_real_, btl = FALSE, cgc = 0, inc = 0, dpp = 0,
    bal = 0, ftb = TRUE, bankrupt = FALSE, lti = -1, home = NA_integer_, gross = 0, net = 0, saving = 0,
    agr = list(integer())
  ))
  add_columns(m, "ho", 12000L, list(
    q = NA_integer_, owner = NA_integer_, res = NA_integer_, sale = NA_integer_, rent = NA_integer_,
    mort = NA_integer_, lease = NA_integer_
  ))
  add_columns(m, "ag", 50000L, list(
    payer = NA_integer_, house = NA_integer_, type = 0L, np = 0L, pay = 0, prin = 0, rate = 0, dp = 0, price = 0,
    btl = FALSE, ftb = FALSE, active = FALSE, bank = FALSE, landlord = NA_integer_
  ))
  add_columns(m, "so", 4000L, list(
    house = NA_integer_, price = 0, init = 0, t0 = 0L, btl = FALSE, yield = 0, active = FALSE, rid = 0L
  ))
  add_columns(m, "ro", 8000L, list(house = NA_integer_, price = 0, init = 0, t0 = 0L, active = FALSE, rid = 0L))
  m$sale_bids <- empty_bids()
  m$rent_bids <- empty_bids()
  m$ss <- new_market_stats(cfg, dat$sale_ref, rental = FALSE)
  m$rs <- new_market_stats(cfg, dat$rent_ref, rental = TRUE)
  m$cb <- list(
    base = cfg$CENTRAL_BANK_INITIAL_BASE_RATE,
    ltv_ftb = cfg$CENTRAL_BANK_LTV_HARD_MAX_FTB,
    ltv_hm = cfg$CENTRAL_BANK_LTV_HARD_MAX_HM,
    ltv_btl = cfg$CENTRAL_BANK_LTV_HARD_MAX_BTL,
    lti_ftb = cfg$CENTRAL_BANK_LTI_SOFT_MAX_FTB,
    lti_hm = cfg$CENTRAL_BANK_LTI_SOFT_MAX_HM,
    frac_ftb = cfg$CENTRAL_BANK_LTI_MAX_FRAC_OVER_SOFT_MAX_FTB,
    frac_hm = cfg$CENTRAL_BANK_LTI_MAX_FRAC_OVER_SOFT_MAX_HM,
    months = cfg$CENTRAL_BANK_LTI_MONTHS_TO_CHECK,
    aff = cfg$CENTRAL_BANK_AFFORDABILITY_HARD_MAX,
    icr = cfg$CENTRAL_BANK_ICR_HARD_MIN
  )
  m$bk <- new.env(parent = emptyenv())
  m$cs <- new.env(parent = emptyenv())
  m$hs <- new.env(parent = emptyenv())
  m$rec <- list()
  m$rec_q <- list()
  m$tx <- list()
  m$rtx <- list()
  m$step_ids <- integer()
  iwalk(as.list(abm_methods), \(f, name) {
    environment(f) <- m
    m[[name]] <- f
  })
  m$bank_init()
  m$credit_init()
  m
}

## ---- Entities ----

## New ids for an entity, growing its columns (by doubling) when they are full
abm_methods$reserve <- function(prefix, k) {
  count <- self[[str_c(prefix, "_count")]]
  cap <- self[[str_c(prefix, "_cap")]]
  if (count + k > cap) {
    extra <- max(count + k, 2L * cap) - cap
    iwalk(self[[str_c(prefix, "_defaults")]], \(d, f) {
      name <- str_c(prefix, "_", f)
      self[[name]] <- c(self[[name]], rep(d, extra))
    })
    self[[str_c(prefix, "_cap")]] <- cap + extra
  }
  self[[str_c(prefix, "_count")]] <- count + k
  count + seq_len(k)
}

## Household and HouseholdBehaviour constructors: new households in social housing, with an income percentile, a
## propensity to save, perhaps the buy-to-let "gene" with an investor type, and their desired bank balance
abm_methods$add_households <- function(ages) {
  k <- length(ages)
  if (k == 0) {
    return(integer())
  }
  ids <- reserve("hh", k)
  pct <- runif(k)
  pts <- runif(k)
  p <- dat$btl_prob
  btl <- runif(k) < cfg$BTL_PROBABILITY_MULTIPLIER * p$values[bin_at(pct, p$first, p$width, p$n)]
  type <- runif(k)
  inc <- income(ages, pct)
  hh_alive[ids] <<- TRUE
  hh_age[ids] <<- ages
  hh_pct[ids] <<- pct
  hh_pts[ids] <<- pts
  hh_btl[ids] <<- btl
  hh_cgc[ids] <<- case_when(
    !btl ~ 0,
    type < cfg$BTL_P_INCOME_DRIVEN ~ cfg$BTL_INCOME_DRIVEN_CAP_GAIN_COEFF,
    type < cfg$BTL_P_INCOME_DRIVEN + cfg$BTL_P_CAPITAL_DRIVEN ~ cfg$BTL_CAPITAL_DRIVEN_CAP_GAIN_COEFF,
    .default = cfg$BTL_MIX_DRIVEN_CAP_GAIN_COEFF
  )
  hh_inc[ids] <<- inc
  hh_bal[ids] <<- desired_balance(inc, pts)
  ids
}

abm_methods$add_house <- function(q) {
  id <- reserve("ho", 1L)
  ho_q[id] <<- q
  id
}

## A PaymentAgreement (mortgage, type 1, or tenancy, type 2), entered in the payer's housePayments
abm_methods$add_agreement <- function(payer, house, type, np = 0L, pay = 0, prin = 0, rate = 0, dp = 0,
                                      price = 0, btl = FALSE, ftb = FALSE, landlord = NA_integer_) {
  a <- reserve("ag", 1L)
  ag_payer[a] <<- payer
  ag_house[a] <<- house
  ag_type[a] <<- type
  ag_np[a] <<- as.integer(np)
  ag_pay[a] <<- pay
  ag_prin[a] <<- prin
  ag_rate[a] <<- rate
  ag_dp[a] <<- dp
  ag_price[a] <<- price
  ag_btl[a] <<- btl
  ag_ftb[a] <<- ftb
  ag_active[a] <<- TRUE
  ag_bank[a] <<- FALSE
  ag_landlord[a] <<- landlord
  hh_agr[[payer]] <<- c(hh_agr[[payer]], a)
  a
}

## housePayments.remove
abm_methods$remove_agreement <- function(a) {
  ag_active[a] <<- FALSE
  p <- ag_payer[a]
  hh_agr[[p]] <<- hh_agr[[p]][hh_agr[[p]] != a]
}

## MortgageAgreement.payoff: pay off up to `amount`; returns what was paid
abm_methods$payoff <- function(a, amount) {
  prin <- ag_prin[a]
  if (amount >= prin) {
    ag_prin[a] <<- 0
    ag_pay[a] <<- 0
    ag_np[a] <<- 0L
    ag_bank[a] <<- FALSE
    prin
  } else {
    ag_pay[a] <<- ag_pay[a] * (prin - amount) / prin
    ag_prin[a] <<- prin - amount
    amount
  }
}

## ---- Income, wealth and taxes ----

## data.EmploymentIncome.getAnnualGrossEmploymentIncome, floored at the government's income support
abm_methods$income <- function(age, pct) {
  d <- dat$income
  a <- pmin(pmax(age, d$first), d$first + d$n * d$width - 1e-7)
  pmax(
    exp(inverse_cdf(d$inv, bin_at(a, d$first, d$width, d$n), pct)),
    cfg$GOVERNMENT_MONTHLY_INCOME_SUPPORT * 12
  )
}

## data.Wealth.getDesiredBankBalance
abm_methods$desired_balance <- function(annual_gross_total, pts) {
  d <- dat$wealth
  upper <- d$first + d$n * d$width
  x <- log(annual_gross_total)
  x <- if_else(x < d$first, d$first, if_else(x > upper, upper - 1e-7, x))
  exp(inverse_cdf(d$inv, bin_at(x, d$first, d$width, d$n), pts))
}

## Government.incomeTaxDue and class1NICsDue
abm_methods$income_tax <- function(gross) {
  limit <- cfg$GOVERNMENT_INCOME_LIMIT_FOR_PERSONAL_ALLOWANCE
  allowance <- cfg$GOVERNMENT_GENERAL_PERSONAL_ALLOWANCE
  allowance <- if_else(gross > limit, pmax(allowance - (gross - limit) / 2, 0), allowance)
  banded(gross, dat$tax, allowance)
}

abm_methods$ni_due <- function(gross) banded(gross, dat$ni, 0)

## Household.getMonthlyNetEmploymentIncome
abm_methods$net_employment <- function(h) hh_inc[h] / 12 - (income_tax(hh_inc[h]) + ni_due(hh_inc[h])) / 12

## Monthly net total income from the agreements as they stand (Household.getMonthlyNetTotalIncome). Finance costs
## relieved from income tax are mortgage payments on owned houses whose resident still has a payment due; in the Java
## code (getAnnualFinanceCosts) this includes an owner-occupier's own mortgage, kept here.
abm_methods$net_total_income <- function(ids) {
  act <- which(ag_active[seq_len(ag_count)])
  rent <- act[ag_type[act] == 2L]
  rent_in <- sum_by(ag_pay[rent] * (ag_np[rent] > 0L), ag_landlord[rent], hh_count)
  mo <- act[ag_type[act] == 1L]
  house <- ag_house[mo]
  payer <- ag_payer[mo]
  res <- ho_res[house]
  lease <- ho_lease[house]
  res_due <- case_when(
    is.na(res) ~ FALSE,
    res == payer ~ ag_np[mo] > 0L,
    !is.na(lease) ~ ag_np[lease] > 0L,
    .default = FALSE
  )
  fin <- 12 * sum_by(ag_pay[mo] * (ho_owner[house] == payer & ag_np[mo] > 0L & res_due), payer, hh_count)
  gross <- hh_inc[ids] / 12 + rent_in[ids]
  gross - (income_tax(12 * gross - fin[ids]) + ni_due(hh_inc[ids])) / 12
}

## HouseholdBehaviour.getLongTermHPAExpectation: expected house price growth, extrapolated from the national index
abm_methods$hpa_expectation <- function() ss$hpa_lt * cfg$HPA_EXPECTATION_FACTOR + cfg$HPA_EXPECTATION_CONST

## ---- Offers ----

## HouseOfferRecord.recalculateHouseSpecificYield
abm_methods$offer_yield <- function(house, price, old) {
  q <- ho_q[house] + 1L
  if_else(price > 0, rs$flow_q[q] * ss$exp_q[q] / price, old)
}

## HouseSaleMarket.offer, updateOffer and removeOffer
abm_methods$sale_offer <- function(house, price, btl) {
  k <- length(house)
  if (k == 0) {
    return(integer())
  }
  ids <- reserve("so", k)
  so_house[ids] <<- house
  so_price[ids] <<- price
  so_init[ids] <<- price
  so_t0[ids] <<- t
  so_btl[ids] <<- btl
  so_active[ids] <<- TRUE
  so_rid[ids] <<- rid + seq_len(k)
  rid <<- rid + k
  so_yield[ids] <<- offer_yield(house, price, 0)
  ho_sale[house] <<- ids
  ids
}

abm_methods$sale_update <- function(ids, price) {
  so_price[ids] <<- price
  so_yield[ids] <<- offer_yield(so_house[ids], price, so_yield[ids])
}

abm_methods$sale_remove <- function(ids) {
  so_active[ids] <<- FALSE
  ho_sale[so_house[ids]] <<- NA_integer_
}

## HouseRentalMarket.offer, updateOffer and removeOffer
abm_methods$rent_offer <- function(house, price) {
  k <- length(house)
  if (k == 0) {
    return(integer())
  }
  ids <- reserve("ro", k)
  ro_house[ids] <<- house
  ro_price[ids] <<- price
  ro_init[ids] <<- price
  ro_t0[ids] <<- t
  ro_active[ids] <<- TRUE
  ro_rid[ids] <<- rid + seq_len(k)
  rid <<- rid + k
  ho_rent[house] <<- ids
  ids
}

abm_methods$rent_update <- function(ids, price) ro_price[ids] <<- price

abm_methods$rent_remove <- function(ids) {
  ro_active[ids] <<- FALSE
  ho_rent[ro_house[ids]] <<- NA_integer_
}

## HouseholdBehaviour.getInitialSalePrice and getInitialRentPrice: the quality's moving-average price times a mark-up
## drawn from data
abm_methods$initial_sale_price <- function(q, principal) {
  pmax(inverse_cdf(dat$sale_markup, 1, runif(length(q))) * ss$exp_q[q + 1L], principal)
}

abm_methods$initial_rent_price <- function(q) inverse_cdf(dat$rent_markup, 1, runif(length(q))) * rs$exp_q[q + 1L]

## Household.putHouseForSale
abm_methods$put_for_sale <- function(houses) {
  if (!length(houses)) {
    return(integer())
  }
  owner <- ho_owner[houses]
  btl <- !coalesce(hh_home[owner] == houses, FALSE)
  sale_offer(houses, initial_sale_price(ho_q[houses], ag_prin[ho_mort[houses]]), btl)
}

## Market bids (HousingMarket.bid)
abm_methods$add_bids <- function(kind, hh, price, btl, ddp) {
  k <- length(hh)
  if (k == 0) {
    return(invisible())
  }
  new <- list(
    hh = as.integer(hh), price = as.double(price), btl = rep(as.logical(btl), length.out = k),
    ddp = rep(as.double(ddp), length.out = k), rid = rid + seq_len(k)
  )
  rid <<- rid + k
  if (kind == "sale") {
    sale_bids <<- map2(sale_bids, new, c)
  } else {
    rent_bids <<- map2(rent_bids, new, c)
  }
}

## ---- Tenancies and inheritance ----

## Household.endTenancy, with the landlord's endOfLettingAgreement: the house goes back on the rental market
abm_methods$end_tenancy <- function(h) {
  home <- hh_home[h]
  ho_res[home] <<- NA_integer_
  rent_offer(home, initial_rent_price(ho_q[home]))
  remove_agreement(ho_lease[home])
  ho_lease[home] <<- NA_integer_
  hh_home[h] <<- NA_integer_
}

## Household.getEvicted
abm_methods$get_evicted <- function(h) {
  home <- hh_home[h]
  remove_agreement(ho_lease[home])
  ho_res[home] <<- NA_integer_
  ho_lease[home] <<- NA_integer_
  hh_home[h] <<- NA_integer_
}

## Household.inheritHouse: the house comes with a null mortgage; a household without a home moves in, a buy-to-let
## investor keeps it to let (or sells it), an owner-occupier sells it and lets it meanwhile
abm_methods$inherit_house <- function(heir, house, old_price) {
  a <- add_agreement(heir, house, 1L, price = old_price, ftb = hh_ftb[heir])
  ho_owner[house] <<- heir
  ho_mort[house] <<- a
  if (!is.na(ho_res[house])) {
    rlang::abort("Inheriting a house with a resident (Household.inheritHouse)")
  }
  home <- hh_home[heir]
  if (is.na(home) || ho_owner[home] != heir) {
    if (!is.na(home)) {
      end_tenancy(heir)
    }
    hh_home[heir] <<- house
    ho_res[house] <<- heir
    hh_ftb[heir] <<- FALSE
  } else {
    if (!hh_btl[heir] || decide_sell_investment(house)) {
      put_for_sale(house)
    }
    rent_offer(house, initial_rent_price(ho_q[house]))
  }
}

## Household.transferAllWealthTo: on death, houses go off the markets, tenants are evicted, the deceased's tenancy
## ends, mortgages are paid off as far as possible (the rest written off), and houses and any positive bank balance
## pass to the heir
abm_methods$transfer_wealth <- function(d, heir) {
  agr <- hh_agr[[d]]
  for (a in agr[order(ag_house[agr])]) {
    house <- ag_house[a]
    if (ho_owner[house] == d) {
      if (!is.na(ho_rent[house])) rent_remove(ho_rent[house])
      if (!is.na(ho_sale[house])) sale_remove(ho_sale[house])
      res <- ho_res[house]
      if (!is.na(res)) {
        if (res != d) get_evicted(res) else ho_res[house] <<- NA_integer_
      }
      inherit_house(heir, house, ag_price[a])
    } else if (isTRUE(hh_home[d] == house)) {
      ho_res[house] <<- NA_integer_
      hh_home[d] <<- NA_integer_
      ho_lease[house] <<- NA_integer_
      rent_offer(house, initial_rent_price(ho_q[house]))
    }
    if (ag_type[a] == 1L) {
      hh_bal[d] <<- hh_bal[d] - payoff(a, ag_prin[a])
    }
    remove_agreement(a)
  }
  hh_bal[heir] <<- hh_bal[heir] + max(0, hh_bal[d])
}

## ---- The bank ----

## Bank.init and resetMonthlyCounters at the start
abm_methods$bank_init <- function() {
  bk$rate <- cfg$BANK_INITIAL_RATE
  bk$credit <- 0
  bk$credit_old <- cfg$BANK_INITIAL_CREDIT_SUPPLY * cfg$TARGET_POPULATION
  bk$ltv_ftb <- cfg$BANK_LTV_HARD_MAX_FTB
  bk$ltv_hm <- cfg$BANK_LTV_HARD_MAX_HM
  bk$ltv_btl <- cfg$BANK_LTV_HARD_MAX_BTL
  bk$lti_ftb <- cfg$BANK_LTI_HARD_MAX_FTB
  bk$lti_hm <- cfg$BANK_LTI_HARD_MAX_HM
  bk$aff <- cfg$BANK_AFFORDABILITY_HARD_MAX
  bk$icr <- cfg$BANK_ICR_HARD_MIN
  walk(c("ftb_over", "ftb", "hm_over", "hm"), \(k) {
    bk[[str_c(k, "_prospec")]] <- 0
    bk[[str_c(k, "_new")]] <- 0
    bk[[str_c(k, "_acc")]] <- 0
    bk[[str_c(k, "_list")]] <- numeric(cb$months - 1)
  })
  bk$max_frac_ftb <- cb$frac_ftb
  bk$max_frac_hm <- cb$frac_hm
  bank_reset()
}

## Bank.getLoanToValueLimit, getHardMaxAffordability, getHardMinICR
abm_methods$ltv_limit <- function(ftb, is_home) {
  if (is_home) {
    if_else(ftb, min(bk$ltv_ftb, cb$ltv_ftb), min(bk$ltv_hm, cb$ltv_hm))
  } else {
    rep(min(bk$ltv_btl, cb$ltv_btl), length(ftb))
  }
}

abm_methods$affordability <- function() min(bk$aff, cb$aff)

abm_methods$icr_min <- function() max(bk$icr, cb$icr)

## Bank.getNPayments: home loans are repaid by age 65; buy-to-let loans need the borrower to be under 65
abm_methods$n_payments <- function(age, is_home) {
  limit <- cfg$BANK_AGE_LIMIT
  years <- cfg$MORTGAGE_DURATION_YEARS
  if (is_home) {
    as.integer(case_when(age <= limit - years ~ years * 12, age <= limit ~ trunc((limit - age) * 12), .default = 0))
  } else {
    as.integer(if_else(age <= limit, years * 12, 0))
  }
}

## Bank.getMonthlyPaymentFactor: repayment for home loans, interest only for buy-to-let
abm_methods$payment_factor <- function(age, is_home) {
  r <- bk$rate / 12
  if (is_home) r / (1 - (1 + r)^(-n_payments(age, TRUE))) else rep(r, length(age))
}

## Bank.getMaxMortgagePrice: the dearest house the bank will lend for, with the whole bank balance as deposit
abm_methods$max_mortgage_price <- function(ids, is_home, lti = hh_lti[ids]) {
  max_dp <- hh_bal[ids] - 0.01
  age <- hh_age[ids]
  price <- max_dp / (1 - ltv_limit(hh_ftb[ids], is_home))
  if (is_home) {
    factor <- payment_factor(age, TRUE)
    afford <- if_else(factor == 1, max_dp, max_dp + affordability() * hh_inc[ids] / 12 / factor)
    price <- pmin(price, afford, max_dp + hh_inc[ids] * lti)
  } else {
    icr <- max_dp / (1 - rs$exp_flow / (icr_min() * bk$rate))
    price <- pmin(price, if_else(icr < 0, Inf, icr))
  }
  if_else(n_payments(age, is_home) == 0L, max_dp, price)
}

## Bank.requestApproval: the mortgage on offer for a house at `price` and a desired down-payment
abm_methods$request_approval <- function(ids, price, ddp, is_home, lti = hh_lti[ids]) {
  age <- hh_age[ids]
  inc <- hh_inc[ids]
  bal <- hh_bal[ids]
  np <- n_payments(age, is_home)
  factor <- payment_factor(age, is_home)
  prin <- price * ltv_limit(hh_ftb[ids], is_home)
  if (is_home) {
    afford <- if_else(factor == 1, 0, affordability() * inc / 12 / factor)
    prin <- pmin(prin, afford, inc * lti)
  } else {
    prin <- pmin(prin, rs$exp_flow * price / (icr_min() * bk$rate))
  }
  prin[np == 0L] <- 0
  dp <- price - prin
  ddp <- pmin(pmin(pmax(ddp, 0), price), bal)
  use <- ddp > dp
  dp[use] <- ddp[use]
  prin[use] <- price[use] - ddp[use]
  if (any(dp > bal)) {
    rlang::abort("Down-payment larger than the bank balance (Bank.requestApproval)")
  }
  list(prin = prin, dp = dp, pay = if_else(np > 0L, prin * factor, 0), np = np, rate = bk$rate / 12, price = prin + dp)
}

## Bank.requestLoan: sign the mortgage, counting it as credit and, for home loans, towards the soft LTI limit
abm_methods$request_loan <- function(h, house, price, ddp, is_home) {
  ap <- request_approval(h, price, ddp, is_home)
  ftb <- is_home && hh_ftb[h]
  a <- add_agreement(h, house, 1L, ap$np, ap$pay, ap$prin, ap$rate, ap$dp, ap$price, btl = !is_home, ftb = ftb)
  if (ap$prin > 0) {
    ag_bank[a] <<- TRUE
    bk$credit <- bk$credit + ap$prin
    credit_record(a)
    if (is_home) {
      k <- if (hh_ftb[h]) "ftb" else "hm"
      soft <- if (hh_ftb[h]) cb$lti_ftb else cb$lti_hm
      bk[[str_c(k, "_new")]] <- bk[[str_c(k, "_new")]] + 1
      if (ap$prin > hh_inc[h] * soft) {
        bk[[str_c(k, "_over_new")]] <- bk[[str_c(k, "_over_new")]] + 1
      }
    }
  }
  a
}

## Bank.getLoanToIncomeLimit: the soft LTI limit binds once this month's approval-in-principle letters over it would
## take the share over its allowance; FTBs and home movers share one quota when their allowances are equal
abm_methods$lti_limit <- function(ftb) {
  shared <- cb$frac_ftb == cb$frac_hm
  over <- if (shared) {
    (bk$ftb_over_prospec + bk$hm_over_prospec + 1) / (bk$ftb_prospec + bk$hm_prospec + 1) > bk$max_frac_ftb
  } else if (ftb) {
    (bk$ftb_over_prospec + 1) / (bk$ftb_prospec + 1) > bk$max_frac_ftb
  } else {
    (bk$hm_over_prospec + 1) / (bk$hm_prospec + 1) > bk$max_frac_hm
  }
  if (ftb) {
    if (over) min(bk$lti_ftb, cb$lti_ftb) else bk$lti_ftb
  } else {
    if (over) min(bk$lti_hm, cb$lti_hm) else bk$lti_hm
  }
}

## Bank.acceptApprovalInPrincipleLetter, for any number of households
abm_methods$accept_aip <- function(bal, price, inc, ftb) {
  bk$ftb_prospec <- bk$ftb_prospec + sum(ftb)
  bk$ftb_over_prospec <- bk$ftb_over_prospec + sum(ftb & price > bal + inc * cb$lti_ftb)
  bk$hm_prospec <- bk$hm_prospec + sum(!ftb)
  bk$hm_over_prospec <- bk$hm_over_prospec + sum(!ftb & price > bal + inc * cb$lti_hm)
}

## Bank.step: next month's mortgage rate moves with the change in credit per household
abm_methods$bank_step <- function() {
  n <- sum(hh_alive[seq_len(hh_count)])
  rate <- bk$rate + cfg$BANK_D_INTEREST_D_DEMAND * (bk$credit - bk$credit_old) / n
  bk$credit_old <- bk$credit
  bk$rate <- max(rate, cb$base)
  bank_reset()
}

## Bank.resetMonthlyCounters and getNextMaxFracProspecOverSoftMaxLTI
abm_methods$bank_reset <- function() {
  next_frac <- \(acc_over, new_over, acc, new, limit) {
    actual <- if (acc + new > 0) (acc_over + new_over) / (acc + new) else 0
    if (actual > limit) 0 else limit - actual
  }
  if (cb$frac_ftb == cb$frac_hm) {
    bk$max_frac_ftb <- next_frac(
      bk$ftb_over_acc + bk$hm_over_acc, bk$ftb_over_new + bk$hm_over_new,
      bk$ftb_acc + bk$hm_acc, bk$ftb_new + bk$hm_new, cb$frac_hm
    )
  } else {
    bk$max_frac_ftb <- next_frac(bk$ftb_over_acc, bk$ftb_over_new, bk$ftb_acc, bk$ftb_new, cb$frac_ftb)
    bk$max_frac_hm <- next_frac(bk$hm_over_acc, bk$hm_over_new, bk$hm_acc, bk$hm_new, cb$frac_hm)
  }
  bk$credit <- 0
  walk(c("ftb_over", "ftb", "hm_over", "hm"), \(k) {
    acc <- str_c(k, "_acc")
    lst <- str_c(k, "_list")
    new <- str_c(k, "_new")
    bk[[str_c(k, "_prospec")]] <- 0
    bk[[acc]] <- bk[[acc]] - bk[[lst]][1] + bk[[new]]
    bk[[lst]] <- c(bk[[lst]][-1], bk[[new]])
    bk[[new]] <- 0
  })
}

## ---- Credit statistics (CreditSupply) ----

abm_methods$credit_init <- function() {
  w <- cfg$ROLLING_WINDOW_SIZE_FOR_CORE_INDICATORS
  cs$idx <- 1L
  cs$n_new <- numeric(w)
  cs$n_ftb <- numeric(w)
  cs$n_btl <- numeric(w)
  cs$credit_ftb <- 0
  cs$credit_hm <- 0
  cs$credit_btl <- 0
  cs$oo <- 0
  cs$btl <- 0
  cs$rate <- bk$rate
}

abm_methods$credit_pre <- function() {
  cs$idx <- t %% cfg$ROLLING_WINDOW_SIZE_FOR_CORE_INDICATORS + 1L
  cs$n_new[cs$idx] <- 0
  cs$n_ftb[cs$idx] <- 0
  cs$n_btl[cs$idx] <- 0
  cs$credit_ftb <- 0
  cs$credit_hm <- 0
  cs$credit_btl <- 0
}

abm_methods$credit_record <- function(a) {
  cs$n_new[cs$idx] <- cs$n_new[cs$idx] + 1
  if (ag_ftb[a]) {
    cs$n_ftb[cs$idx] <- cs$n_ftb[cs$idx] + 1
    cs$credit_ftb <- cs$credit_ftb + ag_prin[a]
  } else if (ag_btl[a]) {
    cs$n_btl[cs$idx] <- cs$n_btl[cs$idx] + 1
    cs$credit_btl <- cs$credit_btl + ag_prin[a]
  } else {
    cs$credit_hm <- cs$credit_hm + ag_prin[a]
  }
}

abm_methods$credit_post <- function() {
  cs$rate <- bk$rate
  live <- which(ag_bank[seq_len(ag_count)])
  cs$oo <- sum(ag_prin[live][!ag_btl[live]])
  cs$btl <- sum(ag_prin[live][ag_btl[live]])
}

## ---- Households ----

## Household.step, first part: income, desired purchase price, payments, consumption and bankruptcy
abm_methods$hh_finances <- function() {
  ids <- which(hh_alive[seq_len(hh_count)])
  step_ids <<- ids
  n <- hh_count
  hh_bankrupt[ids] <<- FALSE
  inc <- income(hh_age[ids], hh_pct[ids])
  hh_inc[ids] <<- inc
  hh_dpp[ids] <<- cfg$BUY_SCALE * inc^cfg$BUY_EXPONENT * exp(cfg$BUY_MU + cfg$BUY_SIGMA * rnorm(length(ids)))
  act <- which(ag_active[seq_len(ag_count)])
  np0 <- ag_np[act]
  rent <- ag_type[act] == 2L
  # rent and finance costs as each landlord's step sees them (see the top of this file)
  r <- act[rent]
  due_seen <- logical(ag_count)
  due_seen[r] <- if_else(ag_landlord[r] < ag_payer[r], np0[rent] > 0L, np0[rent] > 1L)
  rent_in <- sum_by(ag_pay[r] * due_seen[r], ag_landlord[r], n)
  mo <- act[!rent]
  house <- ag_house[mo]
  payer <- ag_payer[mo]
  res <- ho_res[house]
  lease <- ho_lease[house]
  res_due <- case_when(
    is.na(res) ~ FALSE,
    res == payer ~ np0[!rent] > 0L,
    !is.na(lease) ~ due_seen[lease],
    .default = FALSE
  )
  fin <- 12 * sum_by(ag_pay[mo] * (ho_owner[house] == payer & np0[!rent] > 0L & res_due), payer, n)
  gross_m <- inc / 12 + rent_in[ids]
  net_m <- gross_m - (income_tax(12 * gross_m - fin[ids]) + ni_due(inc)) / 12
  hh_gross[ids] <<- 12 * gross_m
  hh_net[ids] <<- net_m
  # PaymentAgreement.makeMonthlyPayment for every agreement: a mortgage's last payment also pays off what is left
  due <- np0 > 0L
  mort <- !rent
  prin1 <- if_else(mort & due, ag_prin[act] * (1 + ag_rate[act]) - ag_pay[act], ag_prin[act])
  np1 <- np0 - due
  last <- mort & due & np1 == 0L
  paid <- if_else(due, ag_pay[act], 0) + if_else(last, prin1, 0)
  ag_np[act] <<- np1
  ag_prin[act] <<- if_else(last, 0, prin1)
  ag_pay[act[last]] <<- 0
  ag_bank[act[last]] <<- FALSE
  housing <- sum_by(paid, ag_payer[act], n)[ids]
  # disposable income, then consumption that relaxes the bank balance towards its desired level
  disposable <- net_m - cfg$ESSENTIAL_CONSUMPTION_FRACTION * cfg$GOVERNMENT_MONTHLY_INCOME_SUPPORT - housing
  bal <- hh_bal[ids] + disposable
  cons <- pmin(
    0.5 * pmax(bal - desired_balance(12 * gross_m, hh_pts[ids]) + disposable, 0),
    12 * gross_m * cfg$MAXIMUM_CONSUMPTION_FRACTION
  )
  bal <- bal - cons
  hh_saving[ids] <<- (disposable - cons) / gross_m
  hh_bankrupt[ids] <<- bal < 0
  hh_bal[ids] <<- if_else(bal < 0, 1, bal)
}

## Household.step: debts left on houses already sold are paid off as far as the bank balance allows. Rare, and run
## before the households manage their houses, where the Java code interleaves the two in order of house id.
abm_methods$hh_old_debts <- function() {
  act <- which(ag_active[seq_len(ag_count)] & ag_type[seq_len(ag_count)] == 1L)
  house <- ag_house[act]
  payer <- ag_payer[act]
  old <- act[ho_owner[house] != payer & !coalesce(ho_res[house] == payer, FALSE)]
  for (a in old[order(ag_payer[old], ag_house[old])]) {
    h <- ag_payer[a]
    hh_bal[h] <<- hh_bal[h] - payoff(a, hh_bal[h])
    if (ag_np[a] == 0L && ag_prin[a] == 0) remove_agreement(a)
  }
}

## Tenancies that end this month (Household.step: renting with no payments left), for tenants stepping before
## (tenant_first) or after their landlords
abm_methods$hh_end_tenancies <- function(tenant_first) {
  ids <- step_ids
  home <- hh_home[ids]
  renting <- ids[!is.na(home) & ho_owner[home] != ids]
  lease <- ho_lease[hh_home[renting]]
  ending <- renting[ag_np[lease] == 0L]
  landlord <- ho_owner[hh_home[ending]]
  ending <- ending[if (tenant_first) ending < landlord else ending > landlord]
  walk(ending, end_tenancy)
  ending
}

## Household.manageHouse for every owned house: offers listed before this month are re-priced (or withdrawn if the
## price no longer covers the mortgage), other houses may be put up for sale, and rents are re-priced
abm_methods$hh_manage_houses <- function() {
  houses <- seq_len(ho_count)
  s <- ho_sale[houses]
  listed <- s[!is.na(s)]
  listed <- listed[so_t0[listed] < t]
  reduce <- runif(length(listed)) < cfg$P_SALE_PRICE_REDUCE
  price <- so_price[listed]
  price[reduce] <- price[reduce] *
    pmax(1 - exp(cfg$REDUCTION_MU + rnorm(sum(reduce)) * cfg$REDUCTION_SIGMA) / 100, 0.5)
  keep <- price > ag_prin[ho_mort[so_house[listed]]]
  sale_update(listed[keep], price[keep])
  sale_remove(listed[!keep])
  # decideToSellHouse: owner-occupiers without the buy-to-let gene sell their homes at random, other houses by yield
  cand <- houses[is.na(s)]
  owner <- ho_owner[cand]
  is_home <- coalesce(hh_home[owner] == cand, FALSE)
  homes <- cand[is_home]
  homes <- homes[!hh_btl[ho_owner[homes]] & runif(length(homes)) < cfg$MONTHLY_P_SELL]
  others <- cand[!is_home]
  put_for_sale(c(homes, others[decide_sell_investment(others)]))
  # rethinkHouseRentPrice
  r <- ho_rent[houses]
  r <- r[!is.na(r)]
  r <- r[ro_t0[r] < t]
  reduce <- runif(length(r)) < cfg$P_RENT_PRICE_REDUCE
  rent <- ro_price[r]
  rent[reduce] <- rent[reduce] *
    pmax(1 - exp(cfg$RENT_REDUCTION_MU + rnorm(sum(reduce)) * cfg$RENT_REDUCTION_SIGMA) / 100, 0.5)
  rent_update(r, rent)
}

## Household.getNProperties: houses owned (each owned house carries a mortgage or null mortgage)
abm_methods$n_properties <- function(owners) {
  if (length(owners) <= 20) {
    return(map_int(owners, \(o) {
      a <- hh_agr[[o]]
      sum(ag_type[a] == 1L & ho_owner[ag_house[a]] == o)
    }))
  }
  act <- which(ag_active[seq_len(ag_count)] & ag_type[seq_len(ag_count)] == 1L)
  mine <- act[ho_owner[ag_house[act]] == ag_payer[act]]
  tabulate(ag_payer[mine], nbins = hh_count)[owners]
}

## HouseholdBehaviour.decideToSellInvestmentProperty: sell when the loan nears maturity and the bank balance cannot
## repay it; otherwise, investors with at least two investment properties sell a vacant one by its expected yield
abm_methods$decide_sell_investment <- function(houses) {
  if (!length(houses)) {
    return(logical())
  }
  owner <- ho_owner[houses]
  mort <- ho_mort[houses]
  q <- ho_q[houses] + 1L
  forced <- ag_np[mort] <= 24L & ag_prin[mort] > hh_bal[owner]
  consider <- !forced & n_properties(owner) >= 3L & !is.na(ho_rent[houses])
  price <- ss$exp_q[q]
  equity <- pmax(0.01, price - ag_prin[mort])
  yield <- ro_price[ho_rent[houses]] * 12 * rs$occ_q[q] / price
  mrate <- if_else(ag_np[mort] > 0L, ag_pay[mort], 0) * 12 / equity
  cg <- hh_cgc[owner]
  eey <- price / equity * ((1 - cg) * yield + cg * hpa_expectation()) - mrate
  p_keep <- sigma(cfg$BTL_CHOICE_INTENSITY * eey)^(1 / 12)
  forced | (consider & coalesce(runif(length(houses)) < 1 - p_keep, FALSE))
}

## HouseholdBehaviour.decideDownPayment
abm_methods$decide_down_payment <- function(ids, price, is_home) {
  bal <- hh_bal[ids]
  dp <- if (is_home) {
    if_else(hh_ftb[ids], bal, ss$hpi * qlnorm(hh_pct[ids], cfg$DOWNPAYMENT_OO_SCALE, cfg$DOWNPAYMENT_OO_SHAPE))
  } else {
    if_else(
      hh_ftb[ids], bal,
      price * pmax(0, cfg$DOWNPAYMENT_BTL_MEAN + cfg$DOWNPAYMENT_BTL_EPSILON * rnorm(length(ids)))
    )
  }
  if_else(bal > price * cfg$DOWNPAYMENT_BANK_BALANCE_FOR_CASH_SALE, price, pmin(dp, bal))
}

## HousingMarketStats.getMaxQualityForPrice: the best quality whose moving-average price the bid affords (-1 if none)
abm_methods$max_quality_for_price <- function(price) {
  map_int(price, \(p) {
    ok <- which(ss$exp_q <= p)
    if (length(ok)) max(ok) - 1L else -1L
  })
}

## HouseholdBehaviour.decideRentOrPurchase: buy-to-let households always buy; others compare the annual cost of buying
## the best quality they can afford (mortgage payments less expected appreciation) with renting it, plus a
## psychological cost of renting
abm_methods$decide_rent_or_purchase <- function(ids, price, ddp, desired, lti) {
  buy <- hh_btl[ids]
  q <- max_quality_for_price(price)
  top <- ss$exp_q[Q]
  consider <- !buy & q >= 0L & !(pmin(desired, top) > max_mortgage_price(ids, TRUE, lti))
  k <- which(consider)
  if (length(k)) {
    price2 <- if_else(q[k] == Q - 1L, top, price[k])
    ap <- request_approval(ids[k], price2, ddp[k], TRUE, lti[k])
    cost_house <- ap$pay * 12 - price2 * hpa_expectation()
    cost_rent <- rs$exp_q[q[k] + 1L] * 12
    p_buy <- sigma(cfg$SENSITIVITY_RENT_OR_PURCHASE * (cost_rent * (1 + cfg$PSYCHOLOGICAL_COST_OF_RENTING) - cost_house))
    buy[k] <- runif(length(k)) < p_buy
  }
  buy
}

## HouseholdBehaviour.getDesiredRentPrice, capped by net income after essential consumption
abm_methods$desired_rent <- function(ids) {
  pmin(
    cfg$DESIRED_RENT_SCALE * hh_inc[ids]^cfg$DESIRED_RENT_EXPONENT *
      exp(cfg$DESIRED_RENT_MU + cfg$DESIRED_RENT_SIGMA * rnorm(length(ids))),
    hh_net[ids] - cfg$ESSENTIAL_CONSUMPTION_FRACTION * cfg$GOVERNMENT_MONTHLY_INCOME_SUPPORT
  )
}

## Household.bidForAHome: bid to buy at the desired price (capped by the maximum mortgage) or to rent
abm_methods$bid_for_a_home <- function(ids) {
  if (!length(ids)) {
    return(invisible())
  }
  binding <- cb$lti_ftb < bk$lti_ftb || cb$lti_hm < bk$lti_hm
  if (!binding) {
    # the soft LTI limit cannot bind, so every household gets the bank's hard limit
    lti <- if_else(hh_ftb[ids], bk$lti_ftb, bk$lti_hm)
    decide_homes(ids, lti)
  } else {
    # first come, first served: each household's limit depends on the letters accepted before it this month
    walk(ids, \(h) decide_homes(h, lti_limit(hh_ftb[h])))
  }
}

abm_methods$decide_homes <- function(ids, lti) {
  hh_lti[ids] <<- lti
  price <- pmin(hh_dpp[ids], max_mortgage_price(ids, TRUE, lti))
  ddp <- decide_down_payment(ids, price, TRUE)
  buy <- decide_rent_or_purchase(ids, price, ddp, hh_dpp[ids], lti)
  add_bids("sale", ids[buy], price[buy], FALSE, ddp[buy])
  accept_aip(hh_bal[ids[buy]], price[buy], hh_inc[ids[buy]], hh_ftb[ids[buy]])
  add_bids("rent", ids[!buy], desired_rent(ids[!buy]), FALSE, 0)
}

## HouseholdBehaviour.decideToBuyInvestmentProperty: investors with savings above their desired level always want a
## first investment property, and later ones by the expected yield of a house at maximum leverage
abm_methods$decide_buy_investment <- function(ids) {
  if (!length(ids)) {
    return(logical())
  }
  rich <- hh_bal[ids] >= desired_balance(hh_gross[ids], hh_pts[ids])
  first <- rich & n_properties(ids) < 2L
  maxp <- max_mortgage_price(ids, FALSE)
  out <- first
  k <- which(rich & !first & maxp >= ss$exp_q[1])
  if (length(k)) {
    ap <- request_approval(ids[k], maxp[k], 0, FALSE)
    equity <- pmax(0.01, ap$dp)
    cg <- hh_cgc[ids[k]]
    eey <- ap$price / equity * ((1 - cg) * rs$exp_flow + cg * hpa_expectation()) - ap$pay * 12 / equity
    out[k] <- runif(length(k)) < 1 - (1 - sigma(cfg$BTL_CHOICE_INTENSITY * eey))^(1 / 12)
  }
  out
}

## Household.step, last part: housing decisions
abm_methods$hh_decisions <- function() {
  hh_end_tenancies(tenant_first = FALSE)
  ids <- step_ids
  home <- hh_home[ids]
  bid_for_a_home(ids[is.na(home)])
  investors <- ids[!is.na(home) & ho_owner[home] == ids & hh_btl[ids]]
  price <- max_mortgage_price(investors, FALSE)
  buy <- decide_buy_investment(investors)
  add_bids("sale", investors[buy], price[buy], TRUE, decide_down_payment(investors[buy], price[buy], FALSE))
}

## ---- Markets ----

## HousingMarket.clearMarket, with HouseSaleMarket's yield-driven matching for buy-to-let bids: in each round, every
## bid is matched to its best offer (Step 1), then each offer with bids, in the queue's order, picks a winner after any
## bid-up (Step 2). Failed bids go round again; the rest fall through for the month.
abm_methods$clear_market <- function(kind) {
  sale <- kind == "sale"
  bids <- if (sale) sale_bids else rent_bids
  b_hh <- bids$hh
  b_price <- bids$price
  b_btl <- as.logical(bids$btl)
  b_ddp <- bids$ddp
  b_rid <- bids$rid
  repeat {
    offers <- if (sale) which(so_active[seq_len(so_count)]) else which(ro_active[seq_len(ro_count)])
    if (!length(b_hh) || !length(offers)) break
    o_house <- if (sale) so_house[offers] else ro_house[offers]
    o_price <- if (sale) so_price[offers] else ro_price[offers]
    o_rid <- if (sale) so_rid[offers] else ro_rid[offers]
    o_q <- ho_q[o_house]
    xy <- order(o_price, -o_q, o_rid)
    best <- staircase_match(o_price, o_q, xy, b_price)
    if (sale && any(b_btl)) {
      o_yield <- so_yield[offers]
      best[b_btl] <- staircase_match(o_price, o_yield, order(o_price, -o_yield, o_rid), b_price[b_btl])
    }
    keep <- !is.na(best)
    keep[keep] <- ho_owner[o_house[best[keep]]] != b_hh[keep]
    if (!any(keep)) break
    b_hh <- b_hh[keep]
    b_price <- b_price[keep]
    b_btl <- b_btl[keep]
    b_ddp <- b_ddp[keep]
    b_rid <- b_rid[keep]
    best <- best[keep]
    failed <- integer()
    # sequential: each sale changes the state the next one sees
    for (o in xy[xy %in% best]) {
      k <- which(best == o)
      price <- o_price[o]
      if (length(k) > 1) {
        # a geometric number of bid-ups, rare since the log of the number of bids is used
        rescaled <- max(floor(log10(length(k))), 1)
        price <- price * cfg$BIDUP^rgeom(1, (1 - cfg$MONTHS_UNDER_OFFER)^(rescaled - 1))
        k <- k[order(b_price[k], b_rid[k])]
        above <- k[b_price[k] >= price]
        win <- if (length(above) > 1) {
          above[sample.int(length(above), 1)]
        } else if (length(above) == 1) {
          above
        } else {
          price <- b_price[k[length(k)]]
          k[length(k)]
        }
        failed <- c(failed, k[k != win])
      } else {
        win <- k
      }
      if (sale) {
        complete_sale(b_hh[win], b_ddp[win], offers[o], price)
      } else {
        complete_rental(b_hh[win], offers[o], price)
      }
    }
    b_hh <- b_hh[failed]
    b_price <- b_price[failed]
    b_btl <- b_btl[failed]
    b_ddp <- b_ddp[failed]
    b_rid <- b_rid[failed]
  }
  if (sale) sale_bids <<- empty_bids() else rent_bids <<- empty_bids()
}

## HouseSaleMarket.completeTransaction: the seller is paid and pays off its mortgage (Household.completeHouseSale),
## the buyer leaves any tenancy, borrows and moves in or lets the house (completeHousePurchase), then the sale is
## recorded and ownership passes
abm_methods$complete_sale <- function(buyer, ddp, offer, price) {
  house <- so_house[offer]
  seller <- ho_owner[house]
  q <- ho_q[house]
  so_price[offer] <<- price
  sale_remove(offer)
  hh_bal[seller] <<- hh_bal[seller] + price
  mort <- ho_mort[house]
  hh_bal[seller] <<- hh_bal[seller] - payoff(mort, hh_bal[seller])
  if (ag_np[mort] == 0L) remove_agreement(mort)
  if (!is.na(ho_rent[house])) rent_remove(ho_rent[house])
  if (isTRUE(hh_home[seller] == house)) {
    ho_res[house] <<- NA_integer_
    hh_home[seller] <<- NA_integer_
  } else if (!is.na(ho_res[house])) {
    get_evicted(ho_res[house])
  }
  home <- hh_home[buyer]
  if (!is.na(home) && ho_owner[home] != buyer) end_tenancy(buyer)
  is_home <- is.na(hh_home[buyer])
  ftb <- hh_ftb[buyer]
  a <- request_loan(buyer, house, price, ddp, is_home)
  hh_bal[buyer] <<- hh_bal[buyer] - ag_dp[a]
  if (is_home) {
    hh_home[buyer] <<- house
    ho_res[house] <<- buyer
  } else if (is.na(ho_res[house])) {
    rent_offer(house, initial_rent_price(q))
  }
  hh_ftb[buyer] <<- FALSE
  stats_record(ss, q, price, so_t0[offer], a)
  if (t >= record_from) {
    tx[[length(tx) + 1L]] <<- list(
      t = t, house = house, q = q, price = price, list_price = so_init[offer], months_listed = t - so_t0[offer],
      buyer = buyer, seller = seller, ftb = ftb, home = is_home, btl_gene = hh_btl[buyer],
      principal = ag_prin[a], down_payment = ag_dp[a], payment = ag_pay[a], n_payments = ag_np[a],
      income = hh_inc[buyer], net_employment = net_employment(buyer), age = hh_age[buyer],
      bal_after = hh_bal[buyer]
    )
  }
  ho_owner[house] <<- buyer
  ho_mort[house] <<- a
}

## HouseRentalMarket.completeTransaction: a tenancy of 12 to 24 months (Household.completeHouseRental)
abm_methods$complete_rental <- function(renter, offer, price) {
  house <- ro_house[offer]
  ro_price[offer] <<- price
  rent_remove(offer)
  n <- cfg$TENANCY_LENGTH_MIN + sample.int(cfg$TENANCY_LENGTH_MAX - cfg$TENANCY_LENGTH_MIN + 1, 1) - 1L
  a <- add_agreement(renter, house, 2L, np = n, pay = price, landlord = ho_owner[house])
  hh_home[renter] <<- house
  ho_res[house] <<- renter
  ho_lease[house] <<- a
  stats_record(rs, ho_q[house], price, ro_t0[offer], NA)
  if (t >= record_from) {
    rtx[[length(rtx) + 1L]] <<- list(
      t = t, house = house, q = ho_q[house], price = price, list_price = ro_init[offer],
      months_listed = t - ro_t0[offer], renter = renter, landlord = ho_owner[house], income = hh_inc[renter]
    )
  }
}

## ---- Market statistics ----

## HousingMarketStats.preClearingRecord: reset this month's counters
abm_methods$stats_pre <- function(st) {
  st$idx <- t %% cfg$ROLLING_WINDOW_SIZE_FOR_CORE_INDICATORS + 1L
  st$nsales[st$idx] <- 0
  st$c_price <- 0
  st$c_ref <- 0
  st$c_mom <- 0
  st$c_ftb <- 0
  st$c_btl <- 0
  st$c_n_q <- integer(Q)
  st$c_price_q <- numeric(Q)
  st$c_mom_q <- numeric(Q)
}

## HousingMarketStats.recordTransaction
abm_methods$stats_record <- function(st, q, price, t0, a) {
  i <- q + 1L
  st$c_mom <- st$c_mom + (t - t0)
  st$c_mom_q[i] <- st$c_mom_q[i] + (t - t0)
  st$c_price_q[i] <- st$c_price_q[i] + price
  st$c_n_q[i] <- st$c_n_q[i] + 1L
  st$c_ref <- st$c_ref + st$ref[i]
  st$c_price <- st$c_price + price
  st$nsales[st$idx] <- st$nsales[st$idx] + 1
  if (!is.na(a)) {
    if (ag_ftb[a]) st$c_ftb <- st$c_ftb + 1 else if (ag_btl[a]) st$c_btl <- st$c_btl + 1
  }
}

## HousingMarketStats.postClearingRecord: moving averages by quality, the mix-adjusted index and its growth, and each
## quality's price pulled halfway back to the index times its reference price
abm_methods$stats_post <- function(st) {
  sf <- cfg$SMOOTHING_FACTOR
  n <- st$nsales[st$idx]
  st$n_ftb <- st$c_ftb
  st$n_btl <- st$c_btl
  st$sum_ref <- st$c_ref
  st$sum_price <- st$c_price
  st$sum_mom <- st$c_mom
  st$n_q <- st$c_n_q
  st$sum_price_q <- st$c_price_q
  st$sum_mom_q <- st$c_mom_q
  if (n > 0) {
    st$exp_mom <- sf * st$sum_mom / n + (1 - sf) * st$exp_mom
    st$exp_av <- sf * st$sum_price / n + (1 - sf) * st$exp_av
  }
  sold <- st$n_q > 0
  st$exp_q[sold] <- sf * st$sum_price_q[sold] / st$n_q[sold] + (1 - sf) * st$exp_q[sold]
  st$exp_mom_q[sold] <- sf * st$sum_mom_q[sold] / st$n_q[sold] + (1 - sf) * st$exp_mom_q[sold]
  if (n > 0) st$hpi <- st$sum_price / st$sum_ref
  st$hpi_rec <- c(st$hpi_rec[-1], st$hpi)
  st$hpa1 <- hpa(st$hpi_rec, 1)
  st$hpa_lt <- hpa(st$hpi_rec, cfg$HPA_YEARS_TO_CHECK)
  st$exp_q <- cfg$MARKET_AVERAGE_PRICE_DECAY * st$exp_q +
    (1 - cfg$MARKET_AVERAGE_PRICE_DECAY) * st$hpi * st$ref
}

## RentalMarketStats.postClearingRecord: occupancy and gross rental yields by quality
abm_methods$rent_stats_post <- function() {
  stats_post(rs)
  rs$occ_q <- cfg$TENANCY_LENGTH_AVERAGE / (cfg$TENANCY_LENGTH_AVERAGE + rs$exp_mom_q)
  ok <- ss$exp_q > 0
  rs$flow_q[ok] <- rs$exp_q[ok] * 12 * rs$occ_q[ok] / ss$exp_q[ok]
  n <- rs$nsales[rs$idx]
  if (n > 0) rs$flow <- sum(rs$flow_q * rs$n_q) / n
  rs$exp_flow <- cfg$SMOOTHING_FACTOR * rs$flow + (1 - cfg$SMOOTHING_FACTOR) * rs$exp_flow
}

## ---- Demographics and construction ----

## Demographics.step: households age; each monthly age bin short of its expected number gets new households, and each
## bin above it loses households at random, their wealth passing to a random heir
abm_methods$demographics_step <- function() {
  d <- dat$age
  n_bins <- length(d$expected)
  ids <- which(hh_alive[seq_len(hh_count)])
  hh_age[ids] <<- hh_age[ids] + 1 / 12
  bin <- trunc((hh_age[ids] - d$first) / d$width) + 1
  counts <- tabulate(bin, nbins = n_bins)
  gap <- d$expected - counts
  born <- rep(seq_len(n_bins), pmax(gap, 0))
  ages <- (runif(length(born)) + born - 1) * d$width + d$first
  ages <- pmin(ages, (d$first + born * d$width) * (1 - .Machine$double.eps))
  add_households(ages)
  # implementDeaths: in order of id; each death lowers the probability for the rest of its bin
  need <- pmax(-gap, 0)
  need[n_bins] <- counts[n_bins]
  at_risk <- need[bin] > 0
  cand <- ids[at_risk]
  cand_bin <- bin[at_risk]
  u <- runif(length(cand))
  dead <- logical(length(cand))
  for (j in seq_along(cand)) {
    b <- cand_bin[j]
    if (counts[b] > 0 && u[j] < need[b] / counts[b]) {
      dead[j] <- TRUE
      need[b] <- need[b] - 1
      counts[b] <- counts[b] - 1
    }
  }
  # inheritance, in the same order: heirs are drawn from everyone not yet removed, newborns included
  pool <- which(hh_alive[seq_len(hh_count)])
  for (h in cand[dead]) {
    pool <- pool[pool != h]
    hh_alive[h] <<- FALSE
    transfer_wealth(h, pool[sample.int(length(pool), 1)])
  }
}

## Construction.step: the housing stock grows to the target ratio of houses per household; each new house, of random
## quality, is inherited by a random household
abm_methods$construction_step <- function() {
  alive <- which(hh_alive[seq_len(hh_count)])
  target <- trunc(min(length(alive), cfg$TARGET_POPULATION) * cfg$UK_HOUSES_PER_HOUSEHOLD)
  for (i in seq_len(max(target - ho_count, 0))) {
    q <- as.integer(trunc(runif(1) * Q))
    house <- add_house(q)
    inherit_house(alive[sample.int(length(alive), 1)], house, ss$ref[q + 1L])
  }
}

## ---- The monthly step ----

## Household and market statistics after the markets clear (HouseholdStats.record)
abm_methods$hh_stats <- function() {
  ids <- which(hh_alive[seq_len(hh_count)])
  home <- hh_home[ids]
  owner <- !is.na(home) & ho_owner[home] == ids
  n_prop <- n_properties(ids)
  hs$net_income <- 12 * sum(net_total_income(ids))
  hs$owners <- sum(owner & !(hh_btl[ids] & n_prop > 1L))
  hs$btl_active <- sum(owner & hh_btl[ids] & n_prop > 1L)
  hs$renters <- sum(!is.na(home) & !owner)
  hs$homeless <- sum(is.na(home))
  hs$bankrupt <- sum(hh_bankrupt[ids])
  hs$households <- length(ids)
}

## Model.modelStep
abm_methods$step <- function() {
  demographics_step()
  construction_step()
  hh_finances()
  hh_old_debts()
  hh_end_tenancies(tenant_first = TRUE)
  hh_manage_houses()
  hh_decisions()
  credit_pre()
  stats_pre(ss)
  clear_market("sale")
  stats_post(ss)
  stats_pre(rs)
  clear_market("rent")
  rent_stats_post()
  hh_stats()
  credit_post()
  bank_step()
  record()
  t <<- t + 1L
}

## One month's outputs
abm_methods$record <- function() {
  n_sales <- ss$nsales[ss$idx]
  n_rentals <- rs$nsales[rs$idx]
  rec[[t + 1L]] <<- list(
    t = t, households = hs$households, houses = ho_count, hpi = ss$hpi, hpa = ss$hpa1,
    sale_price = if (n_sales > 0) ss$sum_price / n_sales else NA_real_, sales = n_sales,
    ftb_sales = ss$n_ftb, btl_sales = ss$n_btl, months_on_market = ss$exp_mom,
    rent_index = rs$hpi, rent = if (n_rentals > 0) rs$sum_price / n_rentals else NA_real_, rentals = n_rentals,
    rental_yield = rs$exp_flow, mortgages = cs$n_new[cs$idx], ftb_mortgages = cs$n_ftb[cs$idx],
    btl_mortgages = cs$n_btl[cs$idx], credit_ftb = cs$credit_ftb, credit_hm = cs$credit_hm,
    credit_btl = cs$credit_btl, credit_oo_stock = cs$oo, credit_btl_stock = cs$btl, rate = cs$rate,
    net_income = hs$net_income, owners = hs$owners, btl_active = hs$btl_active, renters = hs$renters,
    homeless = hs$homeless, bankrupt = hs$bankrupt
  )
  rec_q[[t + 1L]] <<- list(exp_price = ss$exp_q, n = ss$n_q, sum_price = ss$sum_price_q)
}

## Model.main for one simulation: steps 0 to n_steps, keeping each sale from `record_from`
abm_methods$run <- function(n_steps = cfg$N_STEPS, record_from_step = cfg$TIME_TO_START_RECORDING_TRANSACTIONS,
                            progress = FALSE) {
  record_from <<- as.integer(record_from_step)
  for (i in 0:n_steps) {
    step()
    if (progress && t %% 100L == 0L) cli::cat_line(str_glue("t = {t}"))
  }
  invisible(self)
}

## Consistency of the state, for testing: owners, residents, homes, offers and agreements agree with each other
abm_methods$check_state <- function() {
  ids <- which(hh_alive[seq_len(hh_count)])
  houses <- seq_len(ho_count)
  home <- hh_home[ids]
  problems <- c(
    owner_dead = sum(!hh_alive[ho_owner[houses]]),
    home_resident = sum(!is.na(home) & ho_res[home] != ids),
    resident_home = sum(!is.na(ho_res[houses]) & hh_home[ho_res[houses]] != houses),
    mortgage_owner = sum(!ag_active[ho_mort[houses]] | ag_payer[ho_mort[houses]] != ho_owner[houses]),
    lease_resident = sum(!is.na(ho_lease[houses]) &
      (!ag_active[ho_lease[houses]] | ag_payer[ho_lease[houses]] != ho_res[houses])),
    tenant_lease = sum(!is.na(ho_res[houses]) & ho_res[houses] != ho_owner[houses] & is.na(ho_lease[houses])),
    sale_record = sum(!is.na(ho_sale[houses]) & !so_active[ho_sale[houses]]),
    sale_active = sum(so_active[seq_len(so_count)] & ho_sale[so_house[seq_len(so_count)]] != seq_len(so_count),
      na.rm = TRUE),
    rent_record = sum(!is.na(ho_rent[houses]) & !ro_active[ho_rent[houses]]),
    agreement_list = sum(lengths(hh_agr[ids])) - sum(ag_active[seq_len(ag_count)] & hh_alive[ag_payer[seq_len(ag_count)]])
  )
  problems[problems != 0]
}
