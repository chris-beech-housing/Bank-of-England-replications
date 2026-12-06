## Replicating the Bank of England's agent-based model of the UK housing market (Carro, Hinterschweiger, Uluc and
## Farmer, "Heterogeneous effects and spillovers of macroprudential policy in an agent-based model of the UK housing
## market", Bank of England Staff Working Paper No. 976, April 2022,
## https://www.bankofengland.co.uk/working-paper/2022/heterogeneous-effects-and-spillovers-of-macroprudential-policy-in-model-of-uk-housing-market)
## with an R version of the model, and looking in it for the travelling wave of the travelling wave paper, "The housing
## cycle as a travelling wave of relative growth through the price distribution"
## (https://github.com/chris-beech-housing/Housing-Cycle-Travelling-Wave)
##
## The model has 10,000 households who earn, save, rent, buy, sell, take out mortgages, invest in buy-to-let, age and
## die, and a bank and a central bank. Homes differ only by one quality, in 42 bands. Buyers bid what their income and
## the bank allow and take the best quality their bid reaches; investors take the highest rental yield. Everyone
## expects house prices to grow in line with the national index over the last two years. The paper calibrates it to
## UK data for 2011 and runs two lending policies, a loan-to-value cap and a soft loan-to-income cap. The model uses
## random numbers, so every run is different and results are averages over many runs.
##
## Four parts:
##   1. The R version against the paper: its average statistics and two policies (Tables 3 and 4, Figure 3) and the
##      mortgages and investors of its Figure 2, with the paper's numbers hard-coded beside the R version's. The rental
##      results are left out (the rental market is simulated, as the model needs it).
##   2. The R version against the original Java program, whose results are saved in the Java comparison folder.
##   3. A bug in the original program, in the rule that decides whether an investor has enough savings to buy.
##   4. The travelling wave: the travelling wave paper's heat maps, made the same way from the model's sales and from
##      its own data.
##
## THE MODEL'S CODE
##   Bank of England replication/Agent-based model of the UK housing market/abm_data.R and abm_model.R, an R
##   version of https://github.com/INET-Complexity/housing-model (MIT licence, commit 4e89f5e; its licence is beside
##   them). It reads the model's settings and data from Data/housing-model, in the same folder.
##
## THE HEAT MAPS
##   - Growth is the travelling wave paper's, from its own function, create_monthly_median(): the 12-month log return
##     of each group's monthly median price, smoothed with a 13-month (2x12) moving average. Its figures come from its
##     own function too, plot_log_return_rank(). As in the travelling wave paper, the groups are price deciles and, as
##     a check, fixed groups, so that a change in the mix of homes sold can't cause the pattern: ten groups of Local
##     Authorities for the data, and ten groups of quality bands for the model.
##   - Every group needs sales in every month. The model's 10,000 households buy about 38 homes a month (100,000 for the
##     whole UK), and in some months none, so the heat maps use four runs with 50,000 households, which buy about 200.
##     The paper's authors tested the model with up to two million households, and used 10,000 because calibrating it
##     takes so long (footnote 3). The program gives a larger model more quality bands, so that each still has about one
##     sale a month: 210 for 50,000 households. As a check, four more runs have the published model's 42.
##   - The model has no floor areas, so its deciles are of price. The travelling wave paper's data are price per square
##     metre including stamp duty, its main measure.
##   - The first figure shows the model's first run, from month 500 (once it has settled) for as long as the data. The
##     second shows each decile's growth rank by month since the start of a cycle, from three years before it to eleven
##     after: in the data's two cycles, and in the model on average over its complete cycles. As in the travelling wave
##     paper, a cycle starts in the first month in which any decile's growth is positive again after a fall in every
##     decile. The model's falls are found from the peaks in the trend of its house price index (a Hodrick-Prescott
##     filter with lambda 100,000, as the paper uses for its booms and busts).
##
## HOW TO RUN
##   From a fresh R session: source this file (RStudio). The first time, it simulates every set of runs and saves them in
##   Data/Simulations, in this script's folder (about an hour and a quarter on 8 cores). After that, it reads them and
##   takes about half a minute. It doesn't need Java.
##
## OUTPUTS
##   In the Figures folder beside this script, 2400 x 1736 px like every figure of the travelling wave paper:
##     ABM Figure 2.png         the paper's Figure 2
##     ABM Figure 3.png         the paper's Figure 3
##     ABM growth rank.png      the travelling wave paper's figure, for its data and for the model
##     ABM average cycle.png    the data's two cycles and the model's average cycle
##   Tables printed to the console: the paper's statistics beside the R version's, the two programs' averages, the
##   checks of investors' savings and what the bug does, the larger models, and the fastest-growing decile in each year
##   of a cycle.
##
## RESULTS ON 2026-11-30 (the travelling wave paper's data to September 2026; the paper's values in brackets)
##   1. Against the paper: everything in Tables 3 and 4 is within 1.7% (the largest gap is the average price in busts in
##      the benchmark, 144.1 against 141.7). In the benchmark, loan-to-value is 65.9 (65.8), loan-to-income 2.84 (2.84),
##      approvals 51,551 (51,898), debt-to-income 98.4 (98.0), transactions 99,447 (100,006) and the average price
##      £171,789 (£171,768). Figure 2 is within 1.3 points, but only 0.2% of investors have 25 or more properties
##      (0.9%), as in the original's own runs (0.2-0.3%). Home movers at 3.35 or more under the LTI limit: 31.9% at full
##      precision, 26.0% rounded to pence as in the original's files (25.9%) and 19.0% clearly above it.
##   2. Against the original (64 runs of each): the twelve averages are within 1.4%. Buy-to-let mortgages (-1.1%) and
##      active investors (-0.7%) differ by more than chance easily explains (0.7% and 0.5%), and buy-to-let lending
##      (-1.4%) is borderline. The bug explains all three. Over all 42 statistics, the differences are -1.7% to +4.7%.
##   3. The bug: in 25.0% of the original's checks (25.2% of the R version's), an investor's savings are on the target,
##      and rounding puts 45.2% (47.2%) of those below it, so they can't buy. Among investors without an investment
##      property, 47.7% (47.8%) are on it and 55.6% (57.8%) of those can't buy. If none or all of the investors on the
##      target could buy, buy-to-let mortgages would change by -40% or +24%, lending by -47% or +31%, active investors
##      by -24% or +13%, the index's average by -7% or +4% and its standard deviation by -34% or +5%.
##   4. The wave: in the data's two cycles, the fastest growth moves down from decile 10 to decile 1 while prices rise,
##      over about 3 and 4 years. In the model it zigzags, and in booms it moves up. On average over 23 cycles with 210
##      quality bands, around the end of a bust it moves down, from decile 10 a year before the start of a cycle to 6 at
##      the start and 3 a year after it. As prices rise, it moves up, to deciles 4, 7 and 9 after two, three and four
##      years, and 10 soon after. Over 24 cycles with 42 bands, it goes 10, 5, 2, then 5, 8, 9 and 10. The ten fixed
##      groups of quality bands also move up in booms, less clearly (1.3% of their months have no sales).
##      The larger models behave like the published one: the index's standard deviation is 0.197 (210 bands) and 0.190
##      (42) against 0.202, the average price is 2.5% and 0.1% higher, and cycles last 11 years at the median.

library(tidyverse)
library(slider)
library(patchwork)

options(scipen = 100, width = 200, pillar.sigfig = 5)

setwd("/Users/chrisbeech/Documents/UK housing analysis")

## ---- Settings ----

abm_dir <- "Bank of England replication/Agent-based model of the UK housing market"
data_dir <- file.path(abm_dir, "Data")
sim_dir <- file.path(data_dir, "Simulations")
java_dir <- file.path(data_dir, "Java comparison") # the original program's results
out_dir <- file.path(abm_dir, "Figures")
walk(c(sim_dir, out_dir), \(d) dir.create(d, showWarnings = FALSE, recursive = TRUE))

n_cores <- max(1L, parallel::detectCores() - 2L)
uk_households <- 26442100 # the paper's scale factor, from 10,000 households to the UK
n_deciles <- 10
first_kept <- 500L # benchmark runs keep their sales from here on (the model settles in its first few hundred months)
first_paper <- 1000L # the paper's statistics use months 1,000 to 2,000
settled <- 1e-9 # pounds from its target (a billionth of a pound) within which savings are on it, apart from rounding
reversal <- 0.2 # log points by which the trend must reverse before a turn counts
lambda_hp <- 1e5

t_start <- Sys.time()
tick <- function(what) cli::cat_line(what, ": ", format(round(Sys.time() - t_start, 1)))
## Numbers as text, with `digits` decimals (one value, or one for each number); a dash where there is none
num <- function(x, digits = 1) {
  map2_chr(x, rep_len(digits, length(x)), \(v, d) {
    if (is.na(v)) "–" else scales::label_number(accuracy = 10^-d, big.mark = ",", style_negative = "minus")(v)
  })
}

## ---- The travelling wave paper's definitions, without running its script ----

## Evaluates only the top-level assignments of the names given, so the script itself does not run
load_defs <- function(path, names) {
  walk(as.list(parse(path, keep.source = FALSE)), \(e) {
    if (
      is.call(e) &&
        identical(e[[1]], as.name("<-")) &&
        is.name(e[[2]]) &&
        as.character(e[[2]]) %in% names
    ) {
      eval(e, globalenv())
    }
  })
  found <- map_lgl(names, \(x) exists(x, envir = globalenv(), inherits = FALSE))
  if (!all(found)) rlang::abort(str_glue("Not found in {path}: {str_flatten_comma(names[!found])}"))
}
load_defs(
  "Main analysis.R",
  c(
    "theme_paper", "graph_px", "graph_res", "create_monthly_median", "cycle_trough", "trough_month", "month_x",
    "year_axis", "plotly_rdbu", "plotly_rdbu_values", "rank_fill", "heatmap_theme", "plot_log_return_rank"
  )
)

## ---- The R version of the model ----

source(file.path(abm_dir, "abm_data.R"))
source(file.path(abm_dir, "abm_model.R"))

## ---- Simulations ----

## A set of runs, one for each number in `seeds` (the starting point for a run's random numbers). It is read from sim_dir
## if it is saved there, and simulated if not. Each run keeps its monthly series and the `columns` of its sales from month
## `keep_from`. With `holdings`, it also keeps the number of investment properties of each buy-to-let investor every 12
## months from month 996, as in the model's micro-data (households with more than one house, less the home). `overrides`
## change the model's settings and `edit` its code, a function called in each run's own process, so the change stays in
## that run. `bands` sets the number of quality bands, which otherwise grows with the number of households (42 for 10,000)
sale_columns <- c("t", "q", "price", "home", "ftb", "principal", "income", "age")
simulate_set <- function(
  name, seeds, overrides = list(), keep_from = first_paper, edit = NULL, holdings = FALSE, columns = sale_columns,
  bands = NULL
) {
  path <- file.path(sim_dir, str_glue("{name}.rds"))
  ## What the runs depend on, saved with them: the arguments (with the text of `edit`), and the model's code
  made_with <- list(
    seeds = as.integer(seeds), overrides = overrides, keep_from = as.integer(keep_from), holdings = holdings,
    edit = if (is.null(edit)) NULL else str_c(deparse(edit), collapse = "\n")
  )
  if (!identical(columns, sale_columns)) made_with$columns <- columns
  if (!is.null(bands)) made_with$bands <- as.integer(bands)
  code <- unname(tools::md5sum(file.path(abm_dir, c("abm_data.R", "abm_model.R"))))
  if (file.exists(path)) {
    saved <- read_rds(path)
    if (!identical(saved$made_with, made_with)) {
      rlang::abort(str_glue("The runs in {path} were made with other settings. Delete it to simulate them again."))
    }
    if (!identical(saved$code, code)) {
      cli::cat_line("Note: the runs in ", basename(path), " were made with a different version of the model's code")
    }
    return(saved$runs)
  }
  cfg <- read_abm_config(overrides)
  if (!is.null(bands)) cfg$N_QUALITIES <- bands
  dat <- read_abm_data(cfg)
  run_one <- function(seed) {
    if (!is.null(edit)) edit()
    set.seed(seed)
    m <- new_abm(cfg, dat)
    m$record_from <- as.integer(keep_from)
    sales <- list()
    held <- list()
    walk(0:cfg$N_STEPS, \(i) {
      m$step()
      ## The model's own records of its sales and lettings take a lot of memory, so each year's sales are stored
      ## compactly and both are emptied
      if (i %% 12L == 11L || i == cfg$N_STEPS) {
        if (length(m$tx)) sales[[length(sales) + 1L]] <<- bind_rows(m$tx) |> select(all_of(columns))
        m$tx <- list()
        m$rtx <- list()
      }
      now <- m$t - 1L # the month just simulated
      if (holdings && now %% 12L == 0L && now >= 996L) {
        n <- m$n_properties(which(m$hh_alive[seq_len(m$hh_count)]))
        held[[length(held) + 1L]] <<- tibble(t = now, n_investment = n[n > 1L] - 1L)
      }
    })
    list(seed = seed, rec = bind_rows(m$rec), tx = bind_rows(sales), holdings = bind_rows(held))
  }
  cli::cat_line("Simulating ", name, ": ", length(seeds), " runs on ", n_cores, " cores")
  runs <- parallel::mclapply(seeds, run_one, mc.cores = n_cores, mc.preschedule = FALSE)
  failed <- keep(runs, \(r) inherits(r, "try-error"))
  if (length(failed)) rlang::abort(str_glue("{length(failed)} of {length(runs)} runs of {name} failed: {failed[[1]]}"))
  write_rds(list(made_with = made_with, code = code, runs = runs), path, compress = "gz")
  tick(str_glue("Simulated {name}"))
  runs
}

## ---- The paper's numbers ----

## Table 3 (with Table 1's and 2's averages: mean price-to-income 4.4, mean age 35.3)
paper_table3 <- tribble(
  ~measure, ~label, ~digits, ~Benchmark, ~`LTV cap`, ~`LTI cap`,
  "ltv", "Loan-to-value (%)", 1, 65.8, 63.6, 63.3,
  "lti", "Loan-to-income", 2, 2.84, 2.71, 2.40,
  "approvals", "Mortgage approvals a month", 0, 51898, 50085, 52100,
  "dti", "Debt-to-income (%)", 1, 98, 89.1, 87.9,
  "transactions", "Housing transactions a month", 0, 100006, 100433, 100500,
  "price", "Average sale price (£)", 0, 171768, 166473, 164655
)
## Table 4, £ thousand
paper_table4 <- tribble(
  ~measure, ~label, ~digits, ~Benchmark, ~`LTV cap`, ~`LTI cap`,
  "price_boom", "Average price in booms (£ thousand)", 1, 201.5, 191.1, 189.1,
  "price_bust", "Average price in busts (£ thousand)", 1, 141.7, 141.3, 139.7
)
## The text of Section 5.3 and Figures 4 and 5: the shares of each group's loans with a loan-to-value of 75% or more,
## and with a loan-to-income of 3.35 or more
paper_high <- tribble(
  ~measure, ~label, ~digits, ~Benchmark, ~`LTV cap`, ~`LTI cap`,
  "high_ltv_ftb", "First-time buyers, high loan-to-value (%)", 1, 52, 45, 46,
  "high_ltv_hm", "Home movers, high loan-to-value (%)", 1, 27.8, 26.5, 22,
  "high_lti_ftb", "First-time buyers, high loan-to-income (%)", 1, 30.3, NA, 7.9,
  "high_lti_hm", "Home movers, high loan-to-income (%)", 1, 42.3, NA, 25.9
)
## Figure 3, read off its chart to about 0.1 points (the price bars are within 0.1 of Table 4's): the deviation from
## each run's average in booms and busts, per cent
paper_figure3 <- tribble(
  ~panel, ~experiment, ~boom, ~bust,
  "Mortgage approvals", "Benchmark", 33.7, -34.1,
  "Mortgage approvals", "LTV cap", 25.3, -25.8,
  "Mortgage approvals", "LTI cap", 26.2, -26.9,
  "Housing transactions", "Benchmark", 26.5, -26.9,
  "Housing transactions", "LTV cap", 20.2, -20.8,
  "Housing transactions", "LTI cap", 21.2, -21.6,
  "House prices", "Benchmark", 17.2, -17.5,
  "House prices", "LTV cap", 14.7, -15.1,
  "House prices", "LTI cap", 14.8, -15.2
)
## Figure 2, the model's bars read off its charts to about 0.1-0.2 points, except (h)'s smallest bar; panel (g) is rents
bins <- list(
  ltv = str_c(seq(0, 80, 10), "–", seq(10, 90, 10)),
  lti = c("0–1", "1–2", "2–3", "3–4", "4–5", "5+"),
  pti = c(str_c(0:9, "–", 1:10), "10–20"),
  age = c("16–24", "25–34", "35–44", "45–54", "55–64", "65+"),
  fifth = as.character(1:5),
  held = c("1", "2–4", "5–9", "10–24", "25+")
)
paper_figure2 <- list_rbind(list(
  tibble(panel = "(a) Loan-to-value (%)", bin = bins$ltv, paper = c(1.9, 2.5, 3.6, 5.2, 7.5, 11.3, 16.4, 21.2, 30.0)),
  tibble(panel = "(b) Loan-to-income", bin = bins$lti, paper = c(9, 20, 27, 22.2, 14.6, 7.1)),
  tibble(panel = "(c) Price-to-income", bin = bins$pti, paper = c(1.2, 4.7, 16.6, 23.3, 21.3, 16, 8.7, 4, 1.9, 0.9, 1)),
  tibble(panel = "(d) Borrower's age", bin = bins$age, paper = c(13.3, 39.9, 28.9, 14.5, 3.2, 0)),
  tibble(panel = "(e) High loan-to-value, by price fifth", bin = bins$fifth, paper = c(26.1, 22.9, 20.2, 17.4, 13.1)),
  tibble(panel = "(f) High loan-to-income, by price fifth", bin = bins$fifth, paper = c(12.3, 17.7, 20.8, 23.8, 25.2)),
  tibble(panel = "(h) Investment properties per investor", bin = bins$held, paper = c(48.2, 36.1, 11.5, 3.1, 0.9))
))

## ---- The paper's statistics, from a run ----

## The Bank's indicator for a monthly count. The original's CoreIndicators.getMean() divides two integers, so the mean of
## the latest six months is truncated to a whole number before it is scaled up to the UK, and truncated again. It is
## applied here only to compare like with like, as it takes about 1,100 a month off the paper's approvals and
## transactions; this function reproduces the original's own indicator files exactly
published_indicator <- function(count, households) {
  trunc(trunc(slide_dbl(count, sum, .before = 5, .complete = TRUE) / 6) * uk_households / households)
}

## Hodrick-Prescott trend: the solution of (I + lambda D'D) trend = y, where D takes second differences. Base R and
## sparse matrices from the Matrix package, as the tidyverse has no equivalent
hp_trend <- function(y, lambda = lambda_hp) {
  n <- length(y)
  d <- Matrix::bandSparse(n - 2, n, k = 0:2, diagonals = list(rep(1, n - 2), rep(-2, n - 2), rep(1, n - 2)))
  as.vector(Matrix::solve(Matrix::Diagonal(n) + lambda * Matrix::crossprod(d), y))
}

## Owner-occupiers' mortgages in the paper's months
home_loans <- function(run) {
  run$tx |>
    filter(home, principal > 0, t >= first_paper) |>
    mutate(ltv = 100 * principal / price, lti = principal / income, pti = price / income)
}

## A run's Table 3 and 4 statistics, its boom and bust deviations (Figure 3), and the shares of risky loans. A boom is a
## month in which the trend of the index rises, as in the paper
paper_statistics <- function(run) {
  m <- run$rec |>
    mutate(
      approvals = published_indicator(mortgages, households),
      transactions = published_indicator(sales, households),
      dti = 100 * (credit_oo_stock + credit_btl_stock) / net_income
    ) |>
    filter(t >= first_paper) |>
    mutate(boom = c(diff(hp_trend(hpi)) > 0, NA)) |>
    filter(!is.na(boom))
  deviation <- \(x, b) 100 * (mean(x[m$boom == b], na.rm = TRUE) / mean(x, na.rm = TRUE) - 1)
  loans <- home_loans(run)
  tibble(
    ltv = mean(loans$ltv), lti = mean(loans$lti), approvals = mean(m$approvals), dti = mean(m$dti),
    transactions = mean(m$transactions), price = mean(m$sale_price, na.rm = TRUE),
    price_boom = mean(m$sale_price[m$boom], na.rm = TRUE) / 1000,
    price_bust = mean(m$sale_price[!m$boom], na.rm = TRUE) / 1000,
    pti = mean(loans$pti), age = mean(loans$age),
    high_ltv_ftb = 100 * mean(loans$ltv[loans$ftb] >= 75), high_ltv_hm = 100 * mean(loans$ltv[!loans$ftb] >= 75),
    high_lti_ftb = 100 * mean(loans$lti[loans$ftb] >= 3.35), high_lti_hm = 100 * mean(loans$lti[!loans$ftb] >= 3.35),
    above_lti_hm = 100 * mean(loans$lti[!loans$ftb] >= 3.351),
    rounded_lti_hm = 100 * mean((round(loans$principal, 2) / (12 * round(loans$income / 12, 2)))[!loans$ftb] >= 3.35),
    `Mortgage approvals, boom` = deviation(m$approvals, TRUE), `Mortgage approvals, bust` = deviation(m$approvals, FALSE),
    `Housing transactions, boom` = deviation(m$transactions, TRUE),
    `Housing transactions, bust` = deviation(m$transactions, FALSE),
    `House prices, boom` = deviation(m$sale_price, TRUE), `House prices, bust` = deviation(m$sale_price, FALSE)
  )
}

## A run's shares of owner-occupier mortgages in Figure 2's bins: of each kind of loan, then, of the high loan-to-value
## and high loan-to-income loans, those in each price fifth; and investors by number of investment properties (h)
figure2_shares <- function(run) {
  loans <- home_loans(run) |> mutate(fifth = as.character(ntile(price, 5)))
  share <- function(x, breaks, labels, panel) {
    tibble(bin = cut(x, breaks, labels = labels, right = FALSE, include.lowest = TRUE)) |>
      count(bin, .drop = FALSE) |>
      mutate(panel = panel, bin = as.character(bin), value = 100 * n / sum(n), .keep = "none") |>
      filter(!is.na(bin))
  }
  by_fifth <- \(d, panel) d |> count(bin = fifth) |> complete(bin = bins$fifth, fill = list(n = 0)) |>
    mutate(panel = panel, bin, value = 100 * n / sum(n), .keep = "none")
  out <- list(
    share(loans$ltv, seq(0, 90, 10), bins$ltv, "(a) Loan-to-value (%)"),
    share(loans$lti, c(0:5, Inf), bins$lti, "(b) Loan-to-income"),
    share(loans$pti, c(0:10, 20), bins$pti, "(c) Price-to-income"),
    share(loans$age, c(16, 25, 35, 45, 55, 65, Inf), bins$age, "(d) Borrower's age"),
    by_fifth(filter(loans, ltv >= 75), "(e) High loan-to-value, by price fifth"),
    by_fifth(filter(loans, lti >= 3.35), "(f) High loan-to-income, by price fifth")
  )
  if (nrow(run$holdings)) {
    n <- run$holdings |> filter(t >= first_paper) |> pull(n_investment)
    out <- c(out, list(share(n, c(1, 2, 5, 10, 25, Inf), bins$held, "(h) Investment properties per investor")))
  }
  list_rbind(out)
}

## The mean and standard error over runs of every statistic of a table with one row per run (column `run`) and, if
## named in `by`, per group
over_runs <- function(d, by = character()) {
  d |>
    select(-run) |>
    pivot_longer(-any_of(by), names_to = "measure") |>
    summarise(mean = mean(value), se = sd(value) / sqrt(n()), runs = n(), .by = c(all_of(by), measure))
}

## ---- Cycles in the model ----

## The turns of a series, in order: walking it once and keeping the running extreme (until the first turn, the highest
## and the lowest), a peak or trough is confirmed once the series has reversed from it by `reversal`
turning_points <- function(x) {
  kind <- character()
  at <- integer()
  dir <- 0L
  hi <- lo <- ext <- 1L
  confirm <- function(k, i, d) {
    kind <<- c(kind, k)
    at <<- c(at, i)
    dir <<- d
  }
  walk(seq_along(x), \(i) {
    if (dir == 0L) {
      if (x[i] > x[hi]) hi <<- i
      if (x[i] < x[lo]) lo <<- i
      if (x[i] - x[lo] > reversal) {
        confirm("trough", lo, 1L)
        ext <<- i
      } else if (x[hi] - x[i] > reversal) {
        confirm("peak", hi, -1L)
        ext <<- i
      }
    } else if ((x[i] - x[ext]) * dir > 0) {
      ext <<- i
    } else if ((x[ext] - x[i]) * dir > reversal) {
      confirm(if (dir == 1L) "peak" else "trough", ext, -dir)
      ext <<- i
    }
  })
  tibble(kind, at)
}

## The model's months as dates, so that the travelling wave paper's functions can use them. Month first_kept is January
## 1995, when the travelling wave paper's data begin
month_date <- \(t) as_date("1995-01-01") %m+% months(t - first_kept)

## Monthly medians and growth by price decile from a run's sales, with the travelling wave paper's function
model_medians <- function(sales) {
  medians <- sales |>
    mutate(`Date of Transfer` = month_date(t), Price_inc_Stamp_Duty = price, .keep = "none") |>
    create_monthly_median(group_by_var = "quantile", n_quantiles = n_deciles)
  deciles_a_month <- medians |> summarise(n = n(), .by = Date) |> complete(Date = seq(min(Date), max(Date), "month"))
  stopifnot("Some month has no sales in one of the deciles" = all(coalesce(deciles_a_month$n, 0L) == n_deciles))
  medians
}

## The same by fixed groups of quality bands (`groups` gives each band's), which the function takes as Local
## Authorities. In a month when a group has no sales, its median price is the month before's
model_group_medians <- function(sales, groups) {
  sales <- sales |>
    inner_join(groups, join_by(q)) |>
    mutate(Date = month_date(t))
  without_sales <- sales |>
    summarise(price = median(price), .by = c(group, Date)) |>
    complete(group, Date = seq(min(Date), max(Date), "month")) |>
    mutate(empty = is.na(price)) |>
    arrange(group, Date) |>
    fill(price, .by = group) |>
    filter(empty)
  bind_rows(sales, without_sales) |>
    mutate(`Date of Transfer` = Date, `Local Authority` = group, Price_inc_Stamp_Duty = price, .keep = "none") |>
    create_monthly_median(group_by_var = "Local Authority", n_quantiles = n_deciles)
}

## A run's complete cycles. Each starts as the second cycle does in the travelling wave paper (cycle_trough()): after a
## peak in the trend of the house price index, in the first month in which any decile's growth is positive again after
## every decile's has been negative. One row for each cycle, with its start, its peak and the start of the next
model_cycles <- function(run, medians) {
  index <- run$rec |> filter(t >= first_kept)
  turning_points(hp_trend(log(index$hpi))) |>
    filter(kind == "peak") |>
    mutate(
      peak = month_date(index$t[at]),
      next_start = map_vec(peak, \(p) cycle_trough(medians, from = p)$trough[1], .ptype = as_date(NA)),
      start = lag(next_start)
    ) |>
    filter(!is.na(start), !is.na(next_start), start < peak, peak < next_start) |>
    select(start, peak, next_start)
}

## Each decile's growth and its rank (1 the fastest) by month since the start of each cycle in `starts`, from three
## years before it to eleven years after
around_starts <- function(medians, starts) {
  growth <- medians |>
    filter(!is.na(`2x12-MA_log_return`)) |>
    select(Date, decile = quantile, growth = `2x12-MA_log_return`, rank = growth_rank)
  map(starts, \(s) mutate(growth, month = 12 * (year(Date) - year(s)) + month(Date) - month(s))) |>
    list_rbind(names_to = "cycle") |>
    filter(between(month, -36, 131))
}

## ---- The sets of runs ----

## The paper's two policies: a loan-to-value cap of 85% on home loans, and a soft loan-to-income limit of 3.35 that 15%
## of new home loans may exceed (the config's allowance)
ltv_cap <- list(CENTRAL_BANK_LTV_HARD_MAX_FTB = 0.85, CENTRAL_BANK_LTV_HARD_MAX_HM = 0.85)
lti_cap <- list(CENTRAL_BANK_LTI_SOFT_MAX_FTB = 3.35, CENTRAL_BANK_LTI_SOFT_MAX_HM = 3.35)

## The larger model used for the heat maps, and the columns they need
larger <- list(TARGET_POPULATION = 50000, N_STEPS = 1400)
larger_columns <- c("t", "q", "price", "home")

## The line of the model in which the original's rule checks an investor's savings (part 3), changed by `change`
savings_rule <- "rich <- hh_bal[ids] >= desired_balance(hh_gross[ids], hh_pts[ids])"
edit_savings_rule <- function(change) {
  src <- deparse(abm_methods$decide_buy_investment, width.cutoff = 500)
  hit <- str_which(src, fixed(savings_rule))
  if (length(hit) != 1) rlang::abort("The line that checks investors' savings was not found exactly once")
  abm_methods$decide_buy_investment <- eval(parse(text = change(src, hit)))
}
## Moves the check by `tolerance` pounds. A millionth of a pound either way makes every investor whose savings have
## settled on the target pass (+) or fail (-)
edit_savings <- function(tolerance) {
  edit_savings_rule(\(src, hit) {
    src[hit] <- str_replace(src[hit], fixed("hh_bal[ids] >="), str_glue("hh_bal[ids] + {tolerance} >="))
    src
  })
}
edit_savings_pass <- function() edit_savings(1e-6)
edit_savings_fail <- function() edit_savings(-1e-6)

simulate_everything <- function() {
  list(
    benchmark = simulate_set("Benchmark", 1:32, keep_from = first_kept, holdings = TRUE),
    ltv = simulate_set("LTV cap", 101:116, ltv_cap),
    lti = simulate_set("LTI cap", 201:216, lti_cap),
    savings_pass = simulate_set("Savings bug, every settled investor can buy", 6501:6516, edit = edit_savings_pass),
    savings_fail = simulate_set("Savings bug, no settled investor can buy", 6601:6616, edit = edit_savings_fail),
    large = simulate_set("Benchmark with 50,000 households", 1:4, larger, first_kept, columns = larger_columns),
    large_42 = simulate_set(
      "Benchmark with 50,000 households and 42 quality bands", 21:24, larger, first_kept, columns = larger_columns,
      bands = 42
    )
  )
}

## How often savings are on the target when the rule checks them, and then how often they are below it: counts from 16 runs
## of the unchanged model, every 25 months from month 500. Saved like the other sets
simulate_savings_checks <- function() {
  path <- file.path(sim_dir, "Savings bug, checks by run.rds")
  if (file.exists(path)) return(read_rds(path))
  cfg <- read_abm_config()
  dat <- read_abm_data(cfg)
  run_one <- function(seed) {
    edit_savings_rule(\(src, hit) append(src, str_c(
      "if (t %% 25L == 0L && t >= 500L) gaps[[length(gaps) + 1L]] <<- tibble(",
      "gap = hh_bal[ids] - desired_balance(hh_gross[ids], hh_pts[ids]), first = n_properties(ids) < 2L)"
    ), hit))
    set.seed(seed)
    m <- new_abm(cfg, dat)
    m$gaps <- list()
    walk(0:cfg$N_STEPS, \(i) m$step())
    gaps <- bind_rows(m$gaps)
    bind_rows(all = gaps, `without an investment property` = filter(gaps, first), .id = "investors") |>
      summarise(
        checks = n(), on_target = sum(abs(gap) <= settled), below_target = sum(gap < 0 & abs(gap) <= settled), .by = investors
      ) |>
      mutate(run = seed)
  }
  cli::cat_line("Simulating the savings checks: 16 runs on ", n_cores, " cores")
  checks <- parallel::mclapply(1:16, run_one, mc.cores = n_cores, mc.preschedule = FALSE)
  failed <- keep(checks, \(r) inherits(r, "try-error"))
  if (length(failed)) rlang::abort(str_glue("{length(failed)} of the runs failed: {failed[[1]]}"))
  write_rds(list_rbind(checks), path, compress = "gz")
  tick("Simulated the savings checks")
  list_rbind(checks)
}

## ---- Results ----

sets <- simulate_everything()
benchmark <- sets$benchmark
tick("Simulations read")

print_wide <- \(d, n = 40) print(d, n = n, width = 200)

## ---- 1. The R version against the paper ----

stats <- list(Benchmark = benchmark, `LTV cap` = sets$ltv, `LTI cap` = sets$lti) |>
  imap(\(runs, experiment) imap(runs, \(r, i) paper_statistics(r) |> mutate(experiment, run = i)) |> list_rbind()) |>
  list_rbind()
port_stats <- over_runs(stats, "experiment")

## Every published number of Tables 3 and 4 and of the shares of risky loans, beside the R version's mean over its runs
against_paper <- bind_rows(paper_table3, paper_table4, paper_high) |>
  pivot_longer(c(Benchmark, `LTV cap`, `LTI cap`), names_to = "experiment", values_to = "paper") |>
  inner_join(port_stats, join_by(experiment, measure)) |>
  mutate(gap = mean - paper, gap_pct = 100 * gap / paper)
cli::cat_line(
  "\nThe paper's statistics: the paper | the R version, mean over ",
  str_flatten_comma(unique(str_glue("{against_paper$experiment} {against_paper$runs}"))), " runs"
)
against_paper |>
  mutate(value = str_c(num(paper, digits), " | ", num(mean, digits))) |>
  select(label, experiment, value) |>
  pivot_wider(names_from = experiment, values_from = value) |>
  print_wide()
cli::cat_line(
  "Largest gap in Tables 3 and 4: ",
  against_paper |> filter(measure %in% c(paper_table3$measure, paper_table4$measure)) |>
    slice_max(abs(gap_pct), n = 1) |> str_glue_data("{label}, {experiment}: {round(gap_pct, 1)}%")
)
lti <- port_stats |> filter(experiment == "LTI cap")
cli::cat_line(
  "Home movers at 3.35 or more under the LTI cap: at full precision ", round(lti$mean[lti$measure == "high_lti_hm"], 1),
  ", rounded to pence as in the original's files ", round(lti$mean[lti$measure == "rounded_lti_hm"], 1),
  ", clearly above it ", round(lti$mean[lti$measure == "above_lti_hm"], 1), " (the paper: 25.9)"
)
cli::cat_line(
  "Mean price-to-income ", round(port_stats$mean[port_stats$experiment == "Benchmark" & port_stats$measure == "pti"], 2),
  " (4.4) and borrower's age ", round(port_stats$mean[port_stats$experiment == "Benchmark" & port_stats$measure == "age"], 1), " (35.3)"
)

## Figure 3: deviations from the average in booms and busts
figure3 <- paper_figure3 |>
  pivot_longer(c(boom, bust), names_to = "phase", values_to = "paper") |>
  mutate(measure = str_c(panel, ", ", phase)) |>
  inner_join(port_stats, join_by(experiment, measure))
cli::cat_line("\nFigure 3, deviation from the average in booms and busts (%): the paper | the R version")
figure3 |>
  mutate(value = str_c(num(paper), " | ", num(mean))) |>
  select(panel, phase, experiment, value) |>
  pivot_wider(names_from = experiment, values_from = value) |>
  print_wide()

## Figure 2: each bar, the paper's and the R version's
figure2 <- imap(benchmark, \(r, i) figure2_shares(r) |> mutate(run = i)) |>
  list_rbind() |>
  summarise(port = mean(value), se = sd(value) / sqrt(n()), .by = c(panel, bin)) |>
  right_join(paper_figure2, join_by(panel, bin))
stopifnot("A Figure 2 bar has no counterpart" = all(!is.na(figure2$port)))
cli::cat_line("\nFigure 2, shares (%): the largest gap between the R version's and the paper's bars in each panel")
figure2 |>
  mutate(gap = port - paper) |>
  slice_max(abs(gap), n = 1, by = panel) |>
  arrange(panel) |>
  mutate(across(c(port, gap), \(x) round(x, 1))) |>
  select(panel, bar = bin, paper, port, gap) |>
  print_wide()

## Figure 2(h)'s bar for 25 or more properties, the one that isn't reproduced, in the original's own runs: 2,000 months,
## and the first 2,000 and the rest of 10,000 months at the repository's weight (0.25) and the paper's (0.14)
original_25plus <- bind_rows(
  `2,000-month runs` = read_csv(file.path(java_dir, "investors by number of properties by run.csv"), show_col_types = FALSE) |>
    filter(source == "Java") |>
    mutate(weight = 0.25, window = "1,000-2,000"),
  `10,000-month runs` = read_csv(
    file.path(java_dir, "investors by number of properties, 10,000-month runs (Java).csv"), show_col_types = FALSE
  ),
  .id = "runs"
) |>
  filter(bin == "25+") |>
  summarise(share = mean(share), .by = c(runs, weight, window))
cli::cat_line("\nInvestors with 25 or more properties in the original's own runs (%; the paper: 0.9)")
original_25plus |> mutate(share = round(share, 2)) |> print_wide()

tick("The R version against the paper")

## ---- 2. The R version against the original program ----

## Averages over 64 runs of each program, months 500 to 2,000. Both use random numbers, so their averages differ a little
## by chance even where the programs do the same thing: `chance` is how big a difference could easily be chance (two
## standard errors)
original_rows <- tribble(
  ~stat, ~label, ~scale, ~digits,
  "hpi_mean", "House price index, average", 1, 3,
  "hpi_sd", "House price index, standard deviation", 1, 3,
  "sales_mean", "Sales", 1, 1,
  "sales_ftb_mean", "Sales to first-time buyers", 1, 1,
  "sales_btl_mean", "Sales to buy-to-let investors", 1, 2,
  "mortgages_mean", "New mortgages", 1, 1,
  "ftb_mortgages_mean", "New mortgages to first-time buyers", 1, 1,
  "btl_mortgages_mean", "New buy-to-let mortgages", 1, 2,
  "credit_btl_mean", "New buy-to-let lending (£ thousand)", 1 / 1000, 0,
  "rate_mean", "Mortgage rate (%)", 100, 2,
  "owners_mean", "Owner-occupiers", 1, 0,
  "btl_mean", "Active buy-to-let investors", 1, 0
)
original_all <- read_csv(file.path(java_dir, "monthly statistics by run.csv"), show_col_types = FALSE) |>
  pivot_longer(-c(source, run), names_to = "stat") |>
  filter(is.finite(value)) |>
  summarise(mean = mean(value), v = var(value) / n(), runs = n(), .by = c(source, stat)) |>
  pivot_wider(names_from = source, values_from = c(mean, v, runs)) |>
  filter(v_Java + v_port > 0) |>
  mutate(
    difference = 100 * (mean_port / mean_Java - 1),
    chance = 100 * 2 * sqrt(v_port + v_Java) / abs(mean_Java)
  )
against_original <- original_rows |>
  left_join(original_all, join_by(stat)) |>
  mutate(original = mean_Java * scale, r_version = mean_port * scale)
cli::cat_line(
  "\nThe R version against the original, averages over ", original_all$runs_Java[1], " and ", original_all$runs_port[1],
  " runs (monthly, for 10,000 households). Chance: how big a difference could easily be chance"
)
against_original |>
  mutate(across(c(original, r_version), \(x) num(x, digits)), across(c(difference, chance), \(x) str_c(num(x), "%"))) |>
  select(label, original, r_version, difference, chance) |>
  print_wide()
cli::cat_line(
  "Across all ", nrow(original_all), " statistics compared, the differences run from ",
  num(min(original_all$difference)), "% to ", num(max(original_all$difference)), "%"
)
tick("The R version against the original")

## ---- 3. A bug in the original: the savings rule for investors ----

## The rule, HouseholdBehaviour.decideToBuyInvestmentProperty(), only lets an investor buy if their savings are at least
## their target. But once savings are near the target, each month's spending moves them halfway to it, whatever the
## household's disposable income (the paper's equation 16):
##   savings + income - (savings + income - target + income) / 2 = (savings + target) / 2
## With a steady income, savings settle exactly on the target after about four years, and rounding in the last digit the
## computer stores then decides whether they are "at least" it. Without rounding, savings that rise towards the target
## would never reach it. The paper describes the spending rule (its Appendix A.3), but not this one. In the original's
## version history, the rule needed only 75% of the target until it was removed in April 2020 (commit 6f41e97). It came
## back in September 2020 without the 75% (commit 7c7a278), after spending had started moving savings exactly to the
## target and no longer a month's disposable income above it (commit c526ead, November 2019). A note in the code asks
## whether to keep it
##
## The checks in both programs. The original's counts are from 16 runs of it, with lines added that only count (with them,
## it gives exactly the same results as without)
savings_checks <- bind_rows(
  Original = read_csv(file.path(java_dir, "savings checks by run (Java).csv"), col_types = cols(run = col_character())),
  `R version` = simulate_savings_checks() |> mutate(run = as.character(run)),
  .id = "program"
)
savings_edge <- savings_checks |>
  mutate(settled_share = 100 * on_target / checks, cannot_buy = 100 * below_target / on_target) |>
  select(program, investors, run, settled_share, cannot_buy) |>
  over_runs(c("program", "investors"))
cli::cat_line(
  "\nChecks of investors' savings: the share (%) on the target, to within a billionth of a pound, and of those, the share ",
  "that rounding puts below it, so they can't buy (mean and standard error over 16 runs of each program)"
)
savings_edge |>
  mutate(value = str_c(num(mean), " (", num(se, 2), ")")) |>
  select(program, investors, measure, value) |>
  pivot_wider(names_from = measure, values_from = value) |>
  print_wide()

## Each run's buy-to-let activity and house prices, from month first_kept
investor_statistics <- function(run) {
  run$rec |>
    filter(t >= first_kept) |>
    summarise(
      btl_mortgages = mean(btl_mortgages), btl_lending = mean(credit_btl) / 1000,
      active_investors = 100 * mean(btl_active / households), index_mean = mean(hpi), index_sd = sd(hpi)
    )
}
savings_effect <- list(`as it is` = benchmark, `none can buy` = sets$savings_fail, `all can buy` = sets$savings_pass) |>
  imap(\(runs, settled_investors) {
    imap(runs, \(r, i) investor_statistics(r) |> mutate(settled_investors, run = i)) |> list_rbind()
  }) |>
  list_rbind() |>
  over_runs("settled_investors")
cli::cat_line("\nThe model if none, or all, of the investors whose savings have settled on the target can buy")
savings_effect |>
  mutate(change = 100 * (mean / mean[settled_investors == "as it is"] - 1), .by = measure) |>
  mutate(value = if_else(settled_investors == "as it is", num(mean, 3), str_c(num(mean, 3), " (", num(change), "%)"))) |>
  select(measure, settled_investors, value) |>
  pivot_wider(names_from = settled_investors, values_from = value) |>
  print_wide()
tick("The bug")

## ---- 4. The travelling wave ----

## The travelling wave paper's data: the monthly median price per square metre including stamp duty, in each price
## decile and in each of ten groups of Local Authorities. The last, incomplete month is dropped, as in its script
psqm <- read_csv(
  "Data/pp-stampduty-psqm.csv",
  col_select = c(`Date of Transfer`, `Local Authority`, Price_inc_Stamp_Duty),
  col_types = cols(`Date of Transfer` = col_date(), `Local Authority` = col_character(), .default = col_double()),
  progress = FALSE
)
psqm <- psqm |> filter(`Date of Transfer` < floor_date(max(`Date of Transfer`), "month"))
data_medians <- create_monthly_median(psqm, group_by_var = "quantile", n_quantiles = n_deciles)
data_group_medians <- create_monthly_median(psqm, group_by_var = "Local Authority", n_quantiles = n_deciles)
rm(psqm)
invisible(gc())
tick("The travelling wave paper's data")

## The model: every run's medians and cycles, with 210 quality bands and with the published model's 42
large_runs <- c(sets$large, sets$large_42)
run_panel <- rep(c("model", "model_42"), c(length(sets$large), length(sets$large_42)))
large_medians <- map(large_runs, \(r) model_medians(r$tx))
large_cycles <- map2(large_runs, large_medians, model_cycles) |>
  list_rbind(names_to = "run") |>
  mutate(
    panel = run_panel[run], years = as.numeric(next_start - start) / 365.25, boom = as.numeric(peak - start) / 365.25
  )

## The first run, for as many months as the data, by price decile and by ten groups of quality bands with about as many
## sales each
data_months <- n_distinct(data_medians$Date)
first_run_sales <- filter(sets$large[[1]]$tx, t < first_kept + data_months)
first_run_medians <- model_medians(first_run_sales)
band_groups <- map(sets$large, \(r) count(r$tx, q)) |>
  list_rbind() |>
  summarise(n = sum(n), .by = q) |>
  arrange(q) |>
  mutate(group = as.integer(pmin(floor(n_deciles * (cumsum(n) - n / 2) / sum(n)) + 1, n_deciles))) |>
  select(q, group)
first_run_group_medians <- model_group_medians(first_run_sales, band_groups)
group_sales <- first_run_sales |> inner_join(band_groups, join_by(q)) |> count(t, group)
cli::cat_line(
  "\nQuality bands in each group: ", str_flatten_comma(count(band_groups, group)$n), ". Months without sales in a group: ",
  num(100 * (1 - nrow(group_sales) / (data_months * n_deciles))), "%"
)
large_sales <- map(large_runs, \(r) r$rec |> filter(t >= first_kept) |> select(t, sales)) |> list_rbind()
cli::cat_line(
  "\nThe model with 50,000 households: ", round(mean(large_sales$sales)), " sales a month (at least ", min(large_sales$sales),
  "), against ", num(mean(map_dbl(benchmark, \(r) mean(r$rec$sales[r$rec$t >= first_kept])))), " with 10,000, or ",
  num(mean(map_dbl(benchmark, \(r) mean(r$rec$sales[r$rec$t >= first_kept]))) * uk_households / 10000, 0), " a month for the UK"
)

## The larger models against the published size, from month first_kept, and the cycles
size_statistics <- \(runs, size) imap(runs, \(r, i) {
  r$rec |>
    filter(t >= first_kept) |>
    summarise(
      `House price index, average` = mean(hpi), `House price index, standard deviation` = sd(hpi),
      `Average sale price (£)` = mean(sale_price, na.rm = TRUE), `Mortgage rate (%)` = 100 * mean(rate)
    ) |>
    mutate(size, run = i)
}) |>
  list_rbind()
size_comparison <- bind_rows(
  size_statistics(benchmark, "10,000 households"),
  size_statistics(sets$large, "50,000, 210 bands"),
  size_statistics(sets$large_42, "50,000, 42 bands")
) |>
  over_runs("size")
cli::cat_line("\nThe model with each number of households and quality bands, mean (standard error) over runs")
size_comparison |>
  mutate(value = str_c(num(mean, if_else(mean > 1000, 0, 3)), " (", num(se, if_else(mean > 1000, 0, 3)), ")")) |>
  select(measure, size, value) |>
  pivot_wider(names_from = size, values_from = value) |>
  print_wide()
model_cycle_years <- large_cycles |>
  summarise(cycles = n(), years = median(years), boom = median(boom), .by = panel)
cli::cat_line(
  "\nThe model's complete cycles, with 210 (model) and 42 quality bands (model_42): their number, and the median years in ",
  "each and from its start to its peak"
)
print_wide(model_cycle_years)

## Growth ranks by decile and month since the start of a cycle: the data's two cycles (the first starts where the data's
## growth does), and the model's averages over its cycles. And the months in which prices are falling: those in which the
## average growth of the ten deciles is below zero
data_starts <- c(first = min(filter(data_medians, !is.na(`2x12-MA_log_return`))$Date), second = trough_month)
cycle_ranks <- bind_rows(
  imap(data_starts, \(start, panel) around_starts(data_medians, start) |> mutate(panel)) |> list_rbind(),
  imap(large_medians, \(medians, i) {
    around_starts(medians, filter(large_cycles, run == i)$start) |> mutate(panel = run_panel[i])
  }) |>
    list_rbind()
) |>
  summarise(rank = mean(rank), growth = mean(growth), .by = c(panel, decile, month))
falling <- cycle_ranks |> summarise(growth = mean(growth), .by = c(panel, month)) |> filter(growth < 0)
fastest_decile <- cycle_ranks |> slice_min(rank, n = 1, by = c(panel, month), with_ties = FALSE)
cli::cat_line(
  "\nThe decile with the fastest growth (10 the highest) by year since the start of a cycle: in the data's two cycles, and ",
  "in the model's averages"
)
fastest_decile |>
  filter(month %% 6 == 0, month <= 120) |>
  arrange(month) |>
  mutate(panel, year = month / 12, decile, .keep = "none") |>
  pivot_wider(names_from = year, values_from = decile) |>
  print_wide()
tick("The travelling wave")

## ---- Figures ----

## Chart colours: blue for the R version, and neutral grey and near-black for the paper's own numbers and the intervals,
## so that nothing borrows a colour from the paper
colour_port <- "#2a78d6"
colour_paper <- "#b4bcc8"
ink <- "#0b0b0b"
save_png <- function(p, file) {
  ggsave(
    file.path(out_dir, file), p,
    width = graph_px[["width"]] / graph_res, height = graph_px[["height"]] / graph_res,
    units = "in", dpi = graph_res, bg = "white"
  )
}
clean <- theme_paper() + theme(legend.position = "bottom", panel.grid.minor = element_blank())
source_fill <- scale_fill_manual(values = c("The paper's model" = colour_paper, "R version" = colour_port), name = NULL)

## The paper's Figure 2, bar by bar
fig_shares <- figure2 |>
  select(panel, bin, `The paper's model` = paper, `R version` = port, se) |>
  pivot_longer(c(`The paper's model`, `R version`), names_to = "source", values_to = "share") |>
  mutate(
    source = fct(source, levels = c("The paper's model", "R version")),
    key = fct_inorder(str_c(panel, "\n", bin)), # bins repeat between panels, so each has its own key
    se = if_else(source == "R version", se, NA_real_)
  )
p1 <- ggplot(fig_shares, aes(key, share, fill = source)) +
  geom_col(position = position_dodge2(width = 0.85, padding = 0.1), width = 0.85) +
  geom_linerange(
    aes(ymin = share - 1.96 * se, ymax = share + 1.96 * se), position = position_dodge2(width = 0.85, padding = 0.1),
    linewidth = 0.4, colour = ink, na.rm = TRUE
  ) +
  facet_wrap(vars(panel), ncol = 4, scales = "free") +
  scale_x_discrete(labels = \(x) str_remove(x, "^.*\\n")) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.08))) +
  source_fill +
  labs(
    title = "The paper's Figure 2, its model against the R version: shares of owner-occupier mortgages or investors (%)",
    x = NULL, y = "Share (%)"
  ) +
  clean +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), panel.grid.major.x = element_blank())
save_png(p1, "ABM Figure 2.png")

## The paper's Figure 3: booms above zero, busts below
fig_cycle <- figure3 |>
  mutate(
    panel = fct(panel, levels = unique(paper_figure3$panel)),
    experiment = fct(experiment, levels = unique(paper_figure3$experiment))
  ) |>
  select(panel, experiment, phase, `The paper's model` = paper, `R version` = mean, se) |>
  pivot_longer(c(`The paper's model`, `R version`), names_to = "source", values_to = "deviation") |>
  mutate(source = fct(source, levels = c("The paper's model", "R version")), se = if_else(source == "R version", se, NA_real_))
p2 <- ggplot(fig_cycle, aes(experiment, deviation, fill = source, group = interaction(source, phase))) +
  geom_col(position = position_dodge2(width = 0.8, padding = 0.1), width = 0.8) +
  geom_linerange(
    aes(ymin = deviation - 1.96 * se, ymax = deviation + 1.96 * se), position = position_dodge2(width = 0.8, padding = 0.1),
    linewidth = 0.4, colour = ink, na.rm = TRUE
  ) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.4) +
  facet_wrap(vars(panel), ncol = 3) +
  source_fill +
  scale_y_continuous(labels = scales::label_number(style_negative = "minus")) +
  labs(
    title = "Deviation from the average over the cycle: booms above zero, busts below (the paper's Figure 3)",
    x = NULL, y = "Deviation (%)"
  ) +
  clean +
  theme(panel.grid.major.x = element_blank())
save_png(p2, "ABM Figure 3.png")

## The travelling wave paper's figure, made by its own function from its data (left) and from the model's first run
## (right), for as long: annual log returns by price decile, and the rank of each decile's growth each month. Below
## them, the ranks by fixed group: of Local Authorities for the data and of quality bands for the model. The model's
## years are numbered from its month first_kept
decile_figure <- list(data = data_medians, model = first_run_medians) |> map(\(m) plot_log_return_rank(m, n_deciles))
group_figure <- list(data = data_group_medians, model = first_run_group_medians) |>
  map(\(m) plot_log_return_rank(m, n_deciles, "Local Authority"))
growth_limits <- bind_rows(data_medians, first_run_medians) |> pull(`2x12-MA_log_return`) |> range(na.rm = TRUE)
## The months with growth, as plot_log_return_rank() sets its axis, so the lines and the ranks below them line up
growth_months <- \(m) range(month_x(filter(m, !is.na(`2x12-MA_log_return`))$Date)) + c(-0.5, 0.5) / 12
model_years <- scale_x_continuous(breaks = seq(2000, 2025, 5), labels = \(x) x - 1995, expand = c(0, 0))
## New axes replace the function's own, with a message for each
suppressMessages({
  p_rank <- wrap_plots(
    decile_figure$data[[1]] + labs(title = "England and Wales") +
      coord_cartesian(xlim = growth_months(data_medians), ylim = growth_limits),
    decile_figure$model[[1]] + labs(title = "The model, by year of its first run", y = NULL) +
      coord_cartesian(xlim = growth_months(first_run_medians), ylim = growth_limits),
    decile_figure$data[[2]], decile_figure$model[[2]] + labs(y = NULL) + model_years,
    group_figure$data[[2]] + labs(y = "Local Authorities"), group_figure$model[[2]] + labs(y = "Quality bands") + model_years,
    ncol = 2, guides = "collect"
  ) & theme(legend.position = "bottom", legend.box = "vertical")
})
save_png(p_rank, "ABM growth rank.png")

## The average cycle: the growth rank of each decile by month since the start of a cycle (dashed line), in the
## travelling wave paper's colours, for each of the data's two cycles (top) and, averaged over cycles, for the model
## with 210 and with 42 quality bands (bottom). A black bar below marks falling prices
cycles_of <- \(p) model_cycle_years$cycles[model_cycle_years$panel == p]
panel_titles <- c(
  first = str_glue("England and Wales, from {format(data_starts[['first']], '%B %Y')}"),
  second = str_glue("England and Wales, from {format(data_starts[['second']], '%B %Y')}"),
  model = str_glue("The model, 210 quality bands: average of {cycles_of('model')} cycles"),
  model_42 = str_glue("The model, 42 quality bands: average of {cycles_of('model_42')} cycles")
)
as_panel <- \(x) fct(unname(panel_titles[x]), levels = unname(panel_titles))
p_cycle <- ggplot(mutate(cycle_ranks, panel = as_panel(panel)), aes((month + 0.5) / 12, as.numeric(decile))) +
  geom_raster(aes(fill = rank)) +
  geom_tile(data = mutate(falling, panel = as_panel(panel)), aes(y = 0.25), height = 0.35, fill = ink) +
  geom_vline(xintercept = 0, colour = ink, linetype = "dashed", linewidth = 0.5) +
  facet_wrap(vars(panel), ncol = 2) +
  rank_fill(n_deciles) +
  scale_x_continuous(breaks = seq(-2, 10, 2), labels = scales::label_number(style_negative = "minus"), expand = c(0, 0)) +
  scale_y_continuous(breaks = c(1, 4, 7, 10), expand = c(0, 0)) +
  labs(x = "Years since the start of the cycle", y = "Price decile") +
  clean +
  theme(
    panel.grid = element_blank(), panel.spacing.x = unit(0.8, "cm"), legend.key.width = unit(2, "cm"),
    legend.key.height = unit(0.4, "cm"), legend.title = element_text(margin = margin(r = 12))
  )
save_png(p_cycle, "ABM average cycle.png")
tick("Figures")
