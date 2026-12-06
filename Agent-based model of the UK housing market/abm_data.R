## ---- Agent-based model of the UK housing market: parameters and calibration data ----
##
## Part of an R port of the agent-based model of the UK housing market written by the Institute for New Economic
## Thinking at the University of Oxford with the Bank of England (github.com/INET-Complexity/housing-model, MIT
## licence, commit 4e89f5e), in the version of Carro, Hinterschweiger, Uluc and Farmer (2022), "Heterogeneous effects
## and spillovers of macroprudential policy in an agent-based model of the UK housing market", Bank of England Staff
## Working Paper No. 976. This file reads the model's parameters (config.properties) and calibration data
## (src/main/resources); each function's comment names the Java code it ports.

abm_resources <- file.path(
  "Bank of England replication/Agent-based model of the UK housing market",
  "Data/housing-model/src/main/resources"
)

## Java's Math.round rounds halves up; R's round() rounds them to even
java_round <- function(x) floor(x + 0.5)

## ---- Parameters ----

## Config.getConfigValues: the parameters of config.properties, with `overrides` (a named list) applied before the
## derived parameters are computed, so that an experiment changes them consistently
read_abm_config <- function(overrides = list(), path = file.path(abm_resources, "config.properties")) {
  entries <- read_lines(path) |>
    str_subset("^\\s*[A-Za-z_0-9]+\\s*=") |>
    str_match("^\\s*([A-Za-z_0-9]+)\\s*=\\s*(.*?)\\s*$")
  unknown <- setdiff(names(overrides), entries[, 2])
  if (length(unknown)) rlang::abort(str_glue("Not a setting in {path}: {str_flatten_comma(unknown)}"))
  values <- str_remove_all(entries[, 3], "[\"']")
  map(values, \(v) if (str_detect(v, "^-?[0-9.]+(e-?[0-9]+)?$")) as.numeric(v) else v) |>
    set_names(entries[, 2]) |>
    list_modify(!!!overrides) |>
    with_derived_params()
}

## Config.setDerivedParams
with_derived_params <- function(cfg) {
  houses_per_household <- cfg$UK_DWELLINGS / cfg$UK_HOUSEHOLDS
  list_modify(
    cfg,
    HPI_RECORD_LENGTH = cfg$HPA_YEARS_TO_CHECK * 12 + 3,
    MONTHS_UNDER_OFFER = cfg$DAYS_UNDER_OFFER / 30,
    SMOOTHING_FACTOR = 1 - cfg$CUMULATIVE_WEIGHT_BEYOND_YEAR^(1 / 12),
    HOUSE_PRICES_MEAN = exp(cfg$HOUSE_PRICES_SCALE + cfg$HOUSE_PRICES_SHAPE^2 / 2),
    MONTHLY_P_SELL = 1 / (cfg$HOLD_PERIOD * 12),
    TENANCY_LENGTH_AVERAGE = (cfg$TENANCY_LENGTH_MIN + cfg$TENANCY_LENGTH_MAX) / 2,
    N_PAYMENTS = cfg$MORTGAGE_DURATION_YEARS * 12,
    UK_HOUSES_PER_HOUSEHOLD = houses_per_household,
    N_QUALITIES = java_round(cfg$TARGET_POPULATION * houses_per_household / (cfg$HOLD_PERIOD * 12))
  )
}

## ---- Binned distributions ----

## BinnedData.getBinAt: the (1-based) bin holding x, or the first or last bin for x outside the support
bin_at <- function(x, first, width, n) {
  i <- floor((x - first) / width) + 1
  i[x < first] <- 1
  i[x > first + n * width] <- n
  pmin(i, n)
}

## Pdf.initInverseCDF: the inverse CDF of a binned density at 100 equally spaced probabilities, found by midpoint
## integration on 2,048 steps, keeping the Java code's correction for overshooting each quantile (which carries into
## the next). An iterative integration, so a base R loop; it runs once per distribution.
pdf_inverse_cdf <- function(first, width, values, n_samples = 100) {
  end <- first + length(values) * width
  density <- function(x) {
    if (x < first || x >= end) {
      return(0)
    }
    values[min(floor((x - first) / width) + 1, length(values))] / width
  }
  inv <- c(first, numeric(n_samples - 2), end)
  dx <- (end - first) / 2048
  x <- first + dx / 2
  cp <- 0
  dcp_dx <- 0
  for (i in seq_len(n_samples - 2)) {
    target <- i / (n_samples - 1)
    while (cp < target && x < end) {
      dcp_dx <- density(x)
      cp <- cp + dcp_dx * dx
      x <- x + dx
    }
    if (x < end) {
      x <- x + (target - cp) / dcp_dx
      cp <- target
    } else {
      x <- end
    }
    inv[i + 1] <- x
  }
  inv
}

## Pdf.inverseCumulativeProbability: linear interpolation between the sampled points. Each row of `inv` is one
## distribution, picked by `row`; p is in [0, 1).
inverse_cdf <- function(inv, row, p) {
  n <- ncol(inv)
  i <- floor(p * (n - 1))
  r <- p * (n - 1) - i
  (1 - r) * inv[cbind(row, i + 1)] + r * inv[cbind(row, i + 2)]
}

## BinnedDataDouble(String): bins from a file of lower edge, upper edge and value, after comment lines starting #
read_binned <- function(file) {
  d <- read_csv(
    file.path(abm_resources, basename(file)),
    comment = "#",
    col_names = c("lo", "hi", "value"),
    col_types = "ddd"
  )
  list(first = d$lo[1], width = d$hi[1] - d$lo[1], n = nrow(d), values = d$value)
}

## data.EmploymentIncome and data.Wealth loaders: a binned distribution of the second variable for each bin of the
## first, one row of inverse CDFs per bin. The files' first line is their header; the second variable's bins are those
## of the first record, as in the Java code.
read_conditional <- function(file) {
  d <- read_csv(
    file.path(abm_resources, basename(file)),
    skip = 1,
    col_names = c("lo", "hi", "x_lo", "x_hi", "p"),
    col_types = "ddddd"
  )
  inv <- d |>
    mutate(row = consecutive_id(lo)) |>
    summarise(inv = list(pdf_inverse_cdf(d$x_lo[1], d$x_hi[1] - d$x_lo[1], p)), .by = row) |>
    pull(inv)
  list(
    first = d$lo[1],
    width = d$hi[1] - d$lo[1],
    n = length(inv),
    inv = matrix(list_c(inv), nrow = length(inv), byrow = TRUE)
  )
}

## data.Demographics: the age distribution turned into monthly bins by straight lines between the centres of its
## 10-year bins, and the expected number of households in each monthly bin for the target population, plus a last
## bin, beyond the oldest edge, expected to be empty
read_age_bands <- function(cfg) {
  age <- read_binned(cfg$DATA_AGE_DISTRIBUTION)
  min_age <- trunc(age$first)
  max_age <- trunc(age$first + age$n * age$width)
  width <- 1 / 12
  centres <- min_age + age$width / 2 + (seq_len(age$n) - 1) * age$width
  monthly <- min_age + width / 2 + (seq_len((max_age - min_age) * 12) - 1) * width
  which_line <- findInterval(monthly, centres) + 1 # computeWhichBin, 1-based
  slopes <- diff(age$values) / diff(centres)
  slopes <- c(slopes[1], slopes[1], slopes[-1], slopes[length(slopes)])
  intercepts <- c(NA, age$values[-1], NA) - slopes * c(NA, centres[-1], NA)
  intercepts[1] <- intercepts[2]
  intercepts[length(intercepts)] <- intercepts[length(intercepts) - 1]
  density <- pmax(slopes[which_line] * monthly + intercepts[which_line], 0)
  density <- density / (sum(density) * width)
  list(
    first = age$first,
    width = width,
    expected = c(java_round(cfg$TARGET_POPULATION * density * width), 0)
  )
}

## Government data: tax or National Insurance bands and rates
read_bands <- function(file) {
  read_csv(file.path(abm_resources, basename(file)), comment = "#", col_names = c("band", "rate"), col_types = "dd")
}

## Government.bandedPercentage: tax on x by band, above an untaxed allowance
banded <- function(x, bands, allowance) {
  reduce2(
    bands$band,
    diff(c(0, bands$rate)),
    \(acc, band, step) acc + pmax(x - (band + allowance), 0) * step,
    .init = numeric(length(x))
  )
}

## data.HouseSaleMarket.setupReferencePrices: each quality's reference price, the matching quantile of a log-normal
## price distribution
reference_prices <- function(cfg, scale, shape) {
  qlnorm((seq_len(cfg$N_QUALITIES) - 0.5) / cfg$N_QUALITIES, scale, shape)
}

## Everything the model reads from files, for a given configuration
read_abm_data <- function(cfg) {
  markup <- \(file) {
    d <- read_binned(file)
    matrix(pdf_inverse_cdf(d$first, d$width, d$values), nrow = 1)
  }
  list(
    income = read_conditional(cfg$DATA_INCOME_GIVEN_AGE),
    wealth = read_conditional(cfg$DATA_WEALTH_GIVEN_INCOME),
    age = read_age_bands(cfg),
    btl_prob = read_binned(cfg$DATA_BTL_PROBABILITY),
    sale_markup = markup(cfg$DATA_INITIAL_SALE_MARKUP_DIST),
    rent_markup = markup(cfg$DATA_INITIAL_RENT_MARKUP_DIST),
    tax = read_bands(cfg$DATA_TAX_RATES),
    ni = read_bands(cfg$DATA_NATIONAL_INSURANCE_RATES),
    sale_ref = reference_prices(cfg, cfg$HOUSE_PRICES_SCALE, cfg$HOUSE_PRICES_SHAPE),
    rent_ref = reference_prices(cfg, cfg$RENTAL_PRICES_SCALE, cfg$RENTAL_PRICES_SHAPE)
  )
}
