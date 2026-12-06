## Replicating "A new framework for monitoring risks in the UK housing market"
## (Škrinjarić, Bank Underground, 24 September 2026,
## https://bankunderground.co.uk/2026/09/24/a-new-framework-for-monitoring-risks-in-the-uk-housing-market/)
## on the price per square metre data of the travelling wave paper, "The
## housing cycle as a travelling wave of relative growth through the price
## distribution" (https://github.com/chris-beech-housing/Housing-Cycle-Travelling-Wave)
##
## The post sets out the Bank of England's house price-at-risk model, from
## Škrinjarić, Staff Working Paper 1,193, "Developing a house price-at-risk
## framework for the UK". Quantile regressions of UK house price growth over
## the next year on thirteen standardised macro-financial predictors (Model 7
## of the working paper's Table 1) give the 5th, 25th, 50th, 75th and 95th
## percentiles of the outlook, and a skewed t fitted to them the whole
## distribution. Chart 1 splits the fitted 5th percentile into five groups of
## predictors (demand, supply, financial, exuberance and other); Chart 2 shows
## the distance to the tail (the median less the 5th percentile) and the
## probability that prices fall; Chart 3 compares the regions' coefficients on
## income, the mortgage rate and housing supply. Its prices are the Nationwide
## indices for the UK and the building society's regions; its lines start in
## 1981.
##
## This script's data (the Data folder beside this script, downloaded
## 2026-12-05) and choices, marked *:
##   - House prices: * the travelling wave paper's measure, the monthly median
##     £/m² including stamp duty of the EPC-matched sales in England and Wales
##     (create_monthly_median() of Main analysis.R on
##     Data/pp-stampduty-psqm.csv), for all sales, each region and * each of
##     its ten price deciles; the quarterly mean of the log medians.
##     The outcome is growth over the next four quarters (%).
##   - Sample: * the quarters of predictors from 1998 Q1, when all of them
##     exist (the price data start in 1995, policy uncertainty in 1998,
##     investment in dwellings in 1997), to the last whose outcome is
##     observed.
##   - Predictors, each standardised over the sample; growth and changes on a
##     year earlier:
##       Demand      real GDP growth (ONS ABMI)
##       Supply      investment in dwellings growth (ONS DFEG); oil price
##                   growth (WTI, FRED WTISPLC)
##       Financial   the change in the 2-year fixed mortgage rate at 75% LTV
##                   (BoE IUMBV34, Data/BoE rates); the credit-to-GDP gap
##                   (BIS); UK share price growth (OECD, FRED
##                   SPASTT01GBM661N); * price-to-income growth, the index
##                   over households' disposable income per head (ONS RPHQ
##                   over EBAQ), for the table's price-to-rent row; CPI
##                   inflation (ONS D7G7); financial stress (ECB CISS, UK)
##       Exuberance  * the backward sup ADF statistic (Phillips, Shi and Yu,
##                   2015) of the STL-adjusted log index, windows of 12
##                   quarters or more, one lag. The working paper subtracts
##                   the test's critical value, which leaves a standardised
##                   coefficient unchanged.
##       Other       transactions growth (every Price Paid sale,
##                   Data/pp-stampduty.csv; a region's own for a region);
##                   consumer confidence (OECD CCICP); economic policy
##                   uncertainty (Baker, Bloom and Davis, UK)
##   - Estimation: quantile regression (quantreg) at the five percentiles;
##     * standard errors by a moving-block bootstrap (999 resamples, blocks
##     of four quarters, as each outcome overlaps the next three); pseudo R²
##     of Koenker and Machado. * Fitted quantiles that cross are sorted.
##   - Skewed t (Azzalini), fitted each quarter to the five quantiles by least
##     squares; the probability of a fall is its CDF at zero.
##   - Chart 3: the working paper's Appendix 14 model A at the 5th percentile,
##     fitted for each region and decile with its own prices and
##     transactions: income growth (real GDP per head), the mortgage rate
##     change and housing supply (the gap of investment in dwellings from its
##     Hodrick-Prescott trend, lambda 25,000), with exuberance, the credit
##     gap, policy uncertainty, transactions, financial stress, consumer
##     confidence and share prices. * Income and supply are national: there
##     are no quarterly regional series to 2026. Tried and left out: each
##     region's own new-build sales (Price Paid, region by postcode) as its
##     supply, the same gap from trend, on 1998 Q1 to 2022 Q4 (new builds
##     are registered late after that). They correlate 0.5 to 0.8 with the
##     investment gap; every region's supply coefficient is then -1.3 to
##     +2.4, significant only in Wales (+2.4*), and the pseudo R² unchanged.
##     The post's East is East Anglia, here the East of England.
##   - The post's numbers: Table 1 of the working paper; Chart 1's line and
##     Chart 3's bars read off the images pixel by pixel; Chart 2's peaks by
##     eye.
##   - Beyond the post's data: to 2026 Q3, the outlook for the year to
##     2027 Q1, and the price deciles.
##
## Code: tidyverse throughout, except the numerical cores (hp_trend(),
## adf_t(), the bootstrap's rq.fit() and the skewed t), which are base R
## because the tidyverse has no equivalent; their comments say what each
## step does.
##
## HOW TO RUN
##   From a fresh R session: source this file (RStudio). It takes about
##   2 minutes and 7 GB of memory.
##
## OUTPUTS
##   In the Figures folder beside this script, 2400 x 1736 px like
##   every figure of the travelling wave paper:
##     Tail risk decomposition.png                     the post's Chart 1
##     Distance to tail and probability of a fall.png  Chart 2
##     Coefficients by region and price decile.png     Chart 3, with the deciles
##   Tables printed to the console: the checks, and each chart's numbers
##   beside the post's.
##
## RESULTS ON 2026-12-05, data to September 2026 (the post's values in
## brackets)
##   Checks. 24,669,145 EPC-matched sales and 29,881,767 Price Paid sales;
##     the quarterly index runs from 1995 Q1 to 2026 Q3. 111 quarters of
##     predictors, 1998 Q1 to 2025 Q3. Pseudo R² 0.57 at the 5th percentile,
##     0.41 at the median. The fitted quantiles cross in 19 of 113 quarters;
##     4 of 111 outcomes fall below the fitted 5th percentile (5.5 expected).
##     The skewed t misses the five quantiles by 0.5 pp (root mean square).
##   Table 1, the 5th percentile (pp per standard deviation). Same sign and
##     significant: the mortgage rate change -3.3** (-2.3***), share prices
##     -3.5** (-2.0***), CPI inflation 4.9* (3.5**), transactions 2.1*
##     (2.3***). Same sign, not significant: financial stress -2.6 (-2.1***),
##     investment growth 1.9 (1.2*). Gone: exuberance 0.1 (6.1***) and the
##     credit gap 0.1 (-2.4***). Reversed: GDP growth -2.3 (1.3), policy
##     uncertainty -1.8 (1.1**), price-to-income growth 1.7 (-0.9). With 14
##     parameters on 111 overlapping quarters the 5th percentile nearly
##     passes through the worst outcomes.
##   Chart 1. Correlation 0.63 with the post's line, 1999 Q1 to 2025 Q1.
##     Lowest points: -17.2 in 2009 Q2 (-18.2 in 2009 Q2); -10.1 in 2023 Q4
##     (-11.7 in 2023 Q3); -8.6 in 2001 Q1 (-7.5 in 2000 Q4); -8.5 in 2018 Q1
##     (-5.1 in 2019 Q1); but only -5.3 in 2020 Q4 (-10.8 in 2021 Q1). The
##     2009 trough is supply -6.8 (oil prices -5.1), other -5.5 and
##     financial -4.3 (stress -5.4). In 2023 Q4 the financial group nets to
##     -0.3: the mortgage rate's -16.1 against inflation's +20.2, as both
##     jumped in 2022; the trough is other -10.1 (confidence -7.7, policy
##     uncertainty -3.2).
##   Chart 2. Distance to tail at most 15.0 pp in 2009 Q1 (about 24), 12.0
##     in 2001 Q3 (18), 5.9 in 2020 Q4 (24: the post's Covid spike is
##     missing). Probability of a fall 68% in 2009 Q2 (100%), 100% in
##     2023 Q4 (97%), 61% in 2018 Q1 (42%), 45% in 2001 Q1 (15%). It
##     averages 49% in the 15 quarters whose prices fell and 13% in the other
##     96.
##   Chart 3. The mortgage rate is negative in every region (the post's in
##     all but the North East) and significant in 8 of 10 (not London or the
##     North West), from -2.9 to -5.3 (+0.4 to -4.6). Housing supply is
##     negative everywhere, East Midlands -3.4** alone significant, including
##     London -2.0 and the South East -1.7, where the post's are positive.
##     Income (national) has the opposite sign to the post's in the South
##     (East of England -2.5 against 4.3*, South West -2.5 against 3.6*,
##     London -1.3 against 3.1*). Deciles: the mortgage rate is -4.6 to -5.4
##     and significant in deciles 3-6, about -3.7 in 1-2 and -1.1 to -1.4 in
##     7-10 (not significant); supply is significant only in deciles 8-9 (-3.4,
##     -3.5).
##   The year ahead. From the predictors of 2026 Q1: the 5th percentile of
##     growth to 2027 Q1 -7.4%, the median 0.0%, the probability of a fall
##     47%. Share prices (-4.5), transactions (-2.8) and policy uncertainty
##     (-2.3) pull the tail down.

library(tidyverse)
library(slider) # create_monthly_median() of Main analysis.R smooths with it
library(quantreg) # rq(): quantile regression (Koenker)
library(readxl) # the policy uncertainty index comes as a spreadsheet

options(scipen = 100, width = 200, pillar.sigfig = 4, lifecycle_verbosity = "warning")

setwd("/Users/chrisbeech/Documents/UK housing analysis")

## ---- Settings ----

post_dir <- "Bank of England replication/A new framework for monitoring risks in the UK housing market"
data_dir <- file.path(post_dir, "Data")
out_dir <- file.path(post_dir, "Figures")
psqm_path <- "Data/pp-stampduty-psqm.csv" # the travelling wave paper's EPC-matched sales, £/m² incl. stamp duty
ppd_path <- "Data/pp-stampduty.csv" # every Price Paid sale: the transactions
mortgage_rate_path <- "Data/BoE rates/IUMBV34.csv" # 2-year fixed rate, 75% LTV, from January 1995

horizon <- 4 # quarters ahead: annual growth one year ahead, as in the post
taus <- c(0.05, 0.25, 0.5, 0.75, 0.95) # the quantiles the skewed t is fitted to
sample_start <- as_date("1998-01-01") # the first quarter every predictor exists (policy uncertainty, housing investment growth)
min_window <- 12 # quarters: the shortest window of the exuberance test
hp_lambda <- 25000 # the smoothing of the housing investment gap (the working paper's footnote 8)
post_last <- as_date("2025-01-01") # the last quarter of the post's charts
n_boot <- 999 # bootstrap replications for the standard errors
set.seed(1)

## The post's Model 7 (the working paper's Table 1): thirteen predictors in
## five groups, each standardised over the sample
model7 <- c(
  gdp_growth = "Demand",
  investment_growth = "Supply",
  oil_growth = "Supply",
  mortgage_rate_change = "Financial",
  credit_gap = "Financial",
  stock_growth = "Financial",
  price_to_income_growth = "Financial",
  inflation = "Financial",
  ciss = "Financial",
  exuberance = "Exuberance",
  transactions_growth = "Other",
  cci = "Other",
  epu = "Other"
)
## The regional model behind Chart 3 (the working paper's Appendix 14, model
## A): income is real GDP per head, supply the housing investment gap
model_a <- c(
  "gdp_pc_growth", "mortgage_rate_change", "exuberance", "credit_gap", "investment_gap",
  "epu", "transactions_growth", "ciss", "cci", "stock_growth"
)
chart3_vars <- c(
  gdp_pc_growth = "Income growth",
  mortgage_rate_change = "Mortgage rate change",
  investment_gap = "Housing supply"
)
predictor_labels <- c(
  gdp_growth = "Real GDP growth",
  gdp_pc_growth = "Real GDP per head growth",
  investment_growth = "Housing investment growth",
  investment_gap = "Housing investment gap",
  oil_growth = "Oil price growth",
  mortgage_rate_change = "Mortgage rate change",
  credit_gap = "Credit-to-GDP gap",
  stock_growth = "Share price growth",
  price_to_income_growth = "Price-to-income growth",
  inflation = "CPI inflation",
  ciss = "Financial stress (CISS)",
  exuberance = "Exuberance",
  transactions_growth = "Transactions growth",
  cci = "Consumer confidence",
  epu = "Policy uncertainty",
  `(Intercept)` = "Constant"
)

## The post's numbers. Model 7 of the working paper's Table 1, 5th and 50th
## percentiles, in percentage points per standard deviation (the table's
## decimals times 100; its stars: 1 = 10%, 2 = 5%, 3 = 1%). The table's two
## share price rows each fill four of its eight models; the post names share
## price growth, whose third value is taken as Model 7's. Its price-to-rent
## row stands for the post's price-to-income growth.
post_table1 <- tribble(
  ~term,                    ~q05,  ~stars05, ~q50,  ~stars50,
  "gdp_growth",              1.3,   0,        4.0,   2,
  "investment_growth",       1.2,   1,       -1.1,   0,
  "oil_growth",             -0.8,   0,       -0.7,   0,
  "mortgage_rate_change",   -2.3,   3,       -1.6,   2,
  "credit_gap",             -2.4,   3,       -1.8,   2,
  "stock_growth",           -2.0,   3,       -2.6,   3,
  "price_to_income_growth", -0.9,   0,        0.4,   0,
  "inflation",               3.5,   2,        3.2,   0,
  "ciss",                   -2.1,   3,        0.9,   0,
  "exuberance",              6.1,   3,        4.3,   3,
  "transactions_growth",     2.3,   3,        1.3,   2,
  "cci",                     0.04,  0,        1.9,   2,
  "epu",                     1.1,   2,       -0.6,   0,
  "(Intercept)",            -0.9,   0,        7.0,   3
)
## The post's Chart 1 line, the fitted 5th percentile (%), read off its image
## pixel by pixel, 1998 Q1 to 2025 Q1 (to about ±0.3 pp; the quarters by
## counting its bars)
post_chart1 <- tibble(
  quarter = seq(as_date("1998-01-01"), post_last, by = "quarter"),
  q05 = c(
    -1.5, -1.0, -1.4, -1.4, -1.5, -0.6, -1.2, -2.8, -3.5, -4.1, -6.7, -7.5, -6.5, -5.8, -4.2, -2.9,
    -1.2, 1.2, 3.4, 3.2, 2.3, 3.3, 3.4, 4.5, 4.8, 3.7, 2.7, 2.5, 1.9, 1.2, -0.2, -3.4,
    -4.6, -2.6, -0.6, 1.0, 2.8, 3.8, 3.4, 1.7, -1.9, -6.1, -10.6, -13.8, -16.0, -18.2, -18.0, -16.0,
    -12.5, -8.1, -6.1, -6.9, -5.5, -3.3, -1.8, -1.4, -2.4, -1.8, -2.0, -0.3, -1.0, -2.9, -1.5, 0.4,
    2.1, 3.6, 4.5, 4.6, 3.3, 2.9, 2.4, 2.1, 2.5, 2.4, 2.3, 2.7, 1.1, 0.8, -0.7, -2.9,
    0.0, -0.3, -1.3, -3.4, -5.1, -5.0, -4.5, -3.8, -3.9, -3.2, -4.6, -7.5, -10.8, -9.2, -6.6, -4.6,
    -2.5, -3.0, -5.3, -8.4, -11.1, -11.1, -11.7, -10.9, -10.1, -9.3, -6.8, -4.9, -3.6
  )
)
## The post's Chart 3, read off its image pixel by pixel (pp per standard
## deviation, to about ±0.1), and whether each bar is solid (significant).
## Its East is the building society's East Anglia, here the East of England.
post_chart3 <- tribble(
  ~region,                    ~gdp_pc_growth, ~mortgage_rate_change, ~investment_gap, ~significant,
  "North East",               -2.59,           0.39,                 -3.63,           "001",
  "Yorkshire and The Humber", -0.44,          -1.23,                 -4.78,           "001",
  "North West",               -0.29,          -1.80,                 -4.63,           "011",
  "East Midlands",             0.81,          -2.59,                 -5.04,           "011",
  "West Midlands",            -0.81,          -2.85,                 -2.48,           "011",
  "East of England",           4.26,          -2.74,                 -7.81,           "111",
  "South East",                1.96,          -1.75,                  1.91,           "110",
  "London",                    3.06,          -4.63,                  0.76,           "110",
  "South West",                3.58,          -1.18,                 -2.48,           "111",
  "Wales",                    -1.91,          -2.06,                 -1.75,           "011"
)
region_order <- post_chart3$region
## The post's Chart 2, its peaks in each episode read off the image by eye
## (to about ±2 pp and ±5%; its time axis is too coarse to date them closer
## than a year). Its lines start in 1981.
post_chart2_peaks <- tribble(
  ~episode,  ~post_dtt, ~post_p_fall,
  "2000-02", 18,        15,
  "2008-10", 24,        100,
  "2017-19", 13,        42,
  "2020-21", 24,        35,
  "2022-25", 9,         97
)

## Colours: not the post's. The project's categorical palette (blue, orange,
## aqua, yellow, then magenta), in an order that passes the colour-vision
## checks for neighbouring segments; the constant in grey; lines near-black.
## Demand, financial and supply keep their colours in Chart 3 (income growth,
## the mortgage rate and housing supply).
group_colours <- c(
  Constant = "#c8c8c8",
  Demand = "#2a78d6",
  Financial = "#eb6834",
  Supply = "#1baf7a",
  Exuberance = "#eda100",
  Other = "#ee7fac"
)
chart3_colours <- c("Income growth" = "#2a78d6", "Mortgage rate change" = "#eb6834", "Housing supply" = "#1baf7a")
line_colour <- "#0b0b0b"
pct <- scales::label_number(accuracy = 1, suffix = "%", style_negative = "minus")

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
t_start <- Sys.time()
tick <- function(what) cli::cat_line(what, ": ", format(round(Sys.time() - t_start, 1)))

## ---- Definitions from Main analysis.R, without running it ----

## Evaluates only the top-level assignments of the names given, so the
## script itself does not run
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

## The travelling wave paper's theme, figure size and text size, and its
## monthly medians
load_defs("Main analysis.R", c("theme_paper", "graph_px", "graph_res", "label_size", "create_monthly_median"))

## ---- Data: the macro series, quarterly ----

## Quarterly means of monthly or daily values, complete quarters only
quarterly_mean <- function(data, date, value, per_quarter) {
  data |>
    mutate(quarter = floor_date({{ date }}, "quarter")) |>
    summarise(value = mean({{ value }}), n = n(), last = max({{ date }}), .by = quarter) |>
    filter(n >= per_quarter, last >= quarter %m+% months(2)) |>
    select(quarter, value)
}
## ONS time series: quarterly rows ("2026 Q2") or monthly rows ("2026 OCT")
read_ons <- function(cdid, monthly = FALSE) {
  raw <- read_csv(file.path(data_dir, str_glue("ONS {cdid}.csv")), col_names = c("period", "value"), col_types = "cc")
  if (monthly) {
    raw |>
      filter(str_detect(period, "^[0-9]{4} [A-Z]{3}$")) |>
      mutate(month = ym(period), value = as.numeric(value)) |>
      quarterly_mean(month, value, 3)
  } else {
    raw |>
      filter(str_detect(period, "^[0-9]{4} Q[1-4]$")) |>
      mutate(quarter = yq(period), value = as.numeric(value), .keep = "none")
  }
}
read_fred <- function(id) {
  read_csv(file.path(data_dir, str_glue("FRED {id}.csv")), col_types = "Dd") |>
    quarterly_mean(observation_date, .data[[id]], 3)
}

macro_raw <- list(
  gdp = read_ons("ABMI"), # real GDP, chained volume, £m
  population = read_ons("EBAQ"), # UK population, quarterly interpolated
  income = read_ons("RPHQ"), # households' gross disposable income, current prices, £m
  investment = read_ons("DFEG"), # investment in dwellings, chained volume, £m, from 1997
  inflation = read_ons("D7G7", monthly = TRUE), # CPI, % on a year earlier
  oil = read_fred("WTISPLC"), # West Texas Intermediate, $ a barrel
  shares = read_fred("SPASTT01GBM661N"), # UK share prices, index
  mortgage_rate = read_csv(mortgage_rate_path, col_types = "cd") |>
    mutate(date = dmy(DATE)) |>
    quarterly_mean(date, IUMBV34, 3),
  cci = read_csv(file.path(data_dir, "OECD CCICP.csv"), show_col_types = FALSE) |>
    mutate(month = ym(TIME_PERIOD)) |>
    quarterly_mean(month, OBS_VALUE, 3),
  ciss = read_csv(file.path(data_dir, "ECB CISS GB.csv"), col_select = c(TIME_PERIOD, OBS_VALUE), col_types = "Dd") |>
    quarterly_mean(TIME_PERIOD, OBS_VALUE, 50),
  credit_gap = read_csv(file.path(data_dir, "BIS credit-to-GDP gap GB.csv"), col_select = c(TIME_PERIOD, OBS_VALUE), col_types = "cd") |>
    mutate(quarter = yq(str_replace(TIME_PERIOD, "-", " ")), value = OBS_VALUE, .keep = "none"),
  epu = read_excel(file.path(data_dir, "UK_Policy_Uncertainty_Data.xlsx")) |>
    filter(str_detect(year, "^[0-9]{4}$")) |>
    mutate(month = make_date(as.integer(year), month)) |>
    quarterly_mean(month, UK_EPU_Index, 3)
)

## The housing investment gap: the deviation (%) of investment in dwellings
## from its Hodrick-Prescott trend. The trend solves (I + lambda D'D) t = y,
## with D the second-difference matrix: base R matrix algebra, as the
## tidyverse has none.
hp_trend <- function(y, lambda) {
  D <- diff(diag(length(y)), differences = 2)
  as.numeric(solve(diag(length(y)) + lambda * crossprod(D), y))
}

macro <- macro_raw |>
  imap(\(d, name) rename(d, "{name}" := value)) |>
  reduce(full_join, by = join_by(quarter)) |>
  arrange(quarter) |>
  filter(quarter >= as_date("1990-01-01")) |>
  complete(quarter = seq(min(quarter), max(quarter), by = "quarter")) |>
  mutate(
    gdp_growth = 100 * (gdp / lag(gdp, 4) - 1),
    gdp_pc_growth = 100 * ((gdp / population) / lag(gdp / population, 4) - 1),
    investment_growth = 100 * (investment / lag(investment, 4) - 1),
    oil_growth = 100 * (oil / lag(oil, 4) - 1),
    stock_growth = 100 * (shares / lag(shares, 4) - 1),
    mortgage_rate_change = mortgage_rate - lag(mortgage_rate, 4),
    income_pc = income / population
  )
investment_gap <- macro |>
  filter(!is.na(investment)) |>
  mutate(investment_gap = 100 * (investment / hp_trend(investment, hp_lambda) - 1)) |>
  select(quarter, investment_gap)
macro <- macro |> left_join(investment_gap, join_by(quarter))
tick("Macro series")

## ---- Data: house prices and transactions ----

## The travelling wave paper's measure: the monthly median £/m² incl. stamp
## duty of the EPC-matched sales, for all of them, each of its price deciles
## (each month's sales ranked by £/m²) and each region. As Main analysis.R,
## the month of the last Date of Transfer is dropped.
psqm <- read_csv(
  psqm_path,
  col_select = c(`Date of Transfer`, Region, Price_inc_Stamp_Duty),
  show_col_types = FALSE
)
last_complete <- floor_date(max(psqm$`Date of Transfer`), "month")
psqm <- psqm |> filter(`Date of Transfer` < last_complete)
psqm_sales <- nrow(psqm)
psqm_monthly <- bind_rows(
  create_monthly_median(psqm, group_by_var = "quantile", n_quantiles = 1) |> mutate(series = "All sales"),
  create_monthly_median(psqm, group_by_var = "quantile", n_quantiles = 10) |> mutate(series = str_c("Decile ", quantile)),
  create_monthly_median(psqm, group_by_var = "Region") |> mutate(series = as.character(Region))
) |>
  select(series, Date, median_price)
rm(psqm)
invisible(gc())

## Seasonal adjustment by STL (loess decomposition; base R stats, no tidyverse
## equivalent), for the exuberance test only: annual growth needs none
stl_sa <- function(quarter, x) {
  fit <- stl(ts(x, start = c(year(min(quarter)), quarter(min(quarter))), frequency = 4), s.window = 7, robust = TRUE)
  x - as.numeric(fit$time.series[, "seasonal"])
}
## The quarterly index: the mean of the months' log medians
prices <- psqm_monthly |>
  mutate(quarter = floor_date(Date, "quarter")) |>
  summarise(lp = mean(log(median_price)), months = n(), .by = c(series, quarter)) |>
  filter(months == 3) |>
  arrange(series, quarter) |>
  mutate(lp_sa = stl_sa(quarter, lp), .by = series) |>
  select(series, quarter, lp, lp_sa)

## Transactions: every sale in the Price Paid data, by region and in all
ppd <- read_csv(ppd_path, col_select = c(`Date of Transfer`, Region), show_col_types = FALSE) |>
  filter(`Date of Transfer` < last_complete)
ppd_sales <- nrow(ppd)
sales_region <- ppd |>
  count(Region, quarter = floor_date(`Date of Transfer`, "quarter"), name = "sales") |>
  filter(quarter %m+% months(3) <= last_complete) # complete quarters
rm(ppd)
invisible(gc())
sales_all <- sales_region |> summarise(sales = sum(sales), .by = quarter)
last_quarter <- max(prices$quarter)
tick("House prices and transactions")

## ---- Exuberance ----

## The backward sup ADF statistic (Phillips, Shi and Yu, 2015) of the
## (seasonally adjusted) log index: at each quarter, the largest Dickey-Fuller
## t statistic of the windows ending there, at least min_window quarters
## long. It measures how explosive growth has been lately. Each ADF regression
## (one lag) is solved by lm.fit(), base R, as the tidyverse has no equivalent.
adf_t <- function(y) {
  dy <- diff(y)
  n <- length(dy)
  X <- cbind(1, y[2:n], dy[1:(n - 1)]) # constant, lagged level, lagged difference
  z <- dy[2:n]
  fit <- lm.fit(X, z)
  s2 <- sum(fit$residuals^2) / (length(z) - ncol(X))
  se <- sqrt(s2 * diag(chol2inv(qr.R(fit$qr)))) # OLS standard errors
  fit$coefficients[2] / se[2]
}
bsadf <- function(y, w0 = min_window) {
  map_dbl(seq_along(y), \(t) {
    if (t < w0) {
      return(NA_real_)
    }
    max(map_dbl(seq_len(t - w0 + 1), \(s) adf_t(y[s:t])))
  })
}

## ---- The predictors of each series ----

## y: annual growth over the next four quarters (%), the post's equation (5)
## with h = 4. The series' own exuberance and price-to-income growth (its
## index over households' disposable income per head); transactions of its
## region, or of England and Wales for all sales and the deciles (which hold
## a tenth of each month's sales by construction).
series_frame <- function(s) {
  region <- s %in% region_order
  sales <- if (region) sales_region |> filter(Region == s) |> select(quarter, sales) else sales_all
  prices |>
    filter(series == s) |>
    left_join(sales, join_by(quarter)) |>
    left_join(macro, join_by(quarter)) |>
    arrange(quarter) |>
    mutate(
      y = 100 * (exp(lead(lp, horizon) - lp) - 1),
      growth = 100 * (exp(lp - lag(lp, horizon)) - 1), # the past year's growth, observed
      exuberance = bsadf(lp_sa),
      transactions_growth = 100 * (sales / lag(sales, 4) - 1),
      price_to_income_growth = 100 * (exp((lp - log(income_pc)) - lag(lp - log(income_pc), 4)) - 1)
    )
}
all_series <- c("All sales", str_c("Decile ", 1:10), region_order)
frames <- map(set_names(all_series), series_frame)
tick("Predictors")

## ---- Quantile regression ----

## rho: the check function the quantile regression minimises
rho <- \(u, tau) u * (tau - (u < 0))

## Standard errors by a moving-block bootstrap: each year-ahead outcome
## overlaps the next three, so the quarters are resampled in blocks of four
## consecutive quarters and the model refitted on each resample (rq.fit() on
## the design matrix, base R matrices: the tidyverse has no equivalent).
block_bootstrap_se <- function(X, y, tau, reps = n_boot, block = horizon) {
  n <- length(y)
  safe_fit <- possibly(\(idx) rq.fit(X[idx, , drop = FALSE], y[idx], tau = tau)$coefficients, otherwise = NULL)
  map(seq_len(reps), \(r) {
    idx <- sample(n - block + 1, ceiling(n / block), replace = TRUE) |>
      map(\(s) s:(s + block - 1)) |>
      list_c() |>
      head(n)
    safe_fit(idx)
  }) |>
    compact() |>
    map(\(b) as_tibble_row(set_names(b, colnames(X)))) |>
    list_rbind() |>
    summarise(across(everything(), sd)) |>
    unlist()
}

## Fits y on the standardised predictors at each tau, on the quarters from
## sample_start whose outcome is observed; returns the coefficients with
## their block-bootstrap standard errors and p values, the pseudo R² of each
## tau (Koenker and Machado: 1 less the check loss over that of the constant
## alone), and the fitted quantiles of every quarter whose predictors exist,
## including those whose outcome is still to come.
fit_hpar <- function(frame, vars, tau = taus) {
  est <- frame |>
    filter(quarter >= sample_start) |>
    drop_na(y, all_of(vars))
  centre <- map_dbl(est[vars], mean)
  spread <- map_dbl(est[vars], sd)
  standardise <- \(d) d |> mutate(across(all_of(vars), \(x) (x - centre[[cur_column()]]) / spread[[cur_column()]]))
  est_z <- standardise(est)
  formula <- reformulate(vars, "y")
  fits <- map(set_names(tau), \(t) rq(formula, tau = t, data = est_z))
  X <- model.matrix(formula, est_z)
  coefs <- imap(fits, \(f, t) {
    se <- block_bootstrap_se(X, est_z$y, as.numeric(t))
    tibble(tau = as.numeric(t), term = names(coef(f)), estimate = coef(f), se = se[names(coef(f))]) |>
      mutate(p = 2 * pnorm(-abs(estimate / se)))
  }) |>
    list_rbind()
  pseudo_r2 <- imap_dbl(fits, \(f, t) {
    t <- as.numeric(t)
    1 - sum(rho(residuals(f), t)) / sum(rho(est$y - quantile(est$y, t, type = 1), t))
  })
  new <- frame |>
    filter(quarter >= sample_start) |>
    drop_na(all_of(vars))
  new_z <- standardise(new)
  fitted <- imap(fits, \(f, t) tibble(quarter = new$quarter, tau = as.numeric(t), q = predict(f, newdata = new_z))) |>
    list_rbind()
  list(
    fits = fits, coefs = coefs, pseudo_r2 = pseudo_r2, fitted = fitted, n = nrow(est),
    sample = range(est$quarter), z = new_z, data = new
  )
}

## ---- The skewed t ----

## Azzalini's skewed t, fitted each quarter to the five fitted quantiles by
## least squares, as in the post (Azzalini and Capitanio, 2003; Adrian,
## Boyarchenko and Giannone, 2019). Its standard form has density
## 2 t(z; nu) T(alpha z sqrt((nu + 1) / (nu + z^2)); nu + 1); the CDF is
## integrated on a grid by the trapezoid rule and inverted by interpolation.
## dt(), pt(), approx() and optim() are base R: the tidyverse has no equivalent.
skt_z <- seq(-30, 30, by = 0.02)
skt_cdf <- function(alpha, nu) {
  dens <- 2 * dt(skt_z, nu) * pt(alpha * skt_z * sqrt((nu + 1) / (nu + skt_z^2)), nu + 1)
  cdf <- cumsum(c(0, diff(skt_z) * (head(dens, -1) + tail(dens, -1)) / 2))
  cdf / last(cdf)
}
## Location xi, scale omega, shape alpha, degrees of freedom nu (2 to 30)
fit_skewed_t <- function(q, tau = taus) {
  loss <- function(theta) {
    cdf <- skt_cdf(theta[3], theta[4])
    z <- approx(cdf, skt_z, xout = tau, ties = "ordered")$y
    sum((q - (theta[1] + theta[2] * z))^2)
  }
  starts <- map(c(-2, 0, 2), \(a) c(q[3], max((q[4] - q[2]) / 1.35, 0.1), a, 10))
  best <- starts |>
    map(\(s) optim(s, loss, method = "L-BFGS-B", lower = c(-Inf, 0.01, -20, 2), upper = c(Inf, Inf, 20, 30), control = list(factr = 1e9))) |>
    keep(\(o) o$convergence == 0) |>
    reduce(\(a, b) if (b$value < a$value) b else a)
  theta <- best$par
  cdf <- skt_cdf(theta[3], theta[4])
  tibble(
    xi = theta[1], omega = theta[2], alpha = theta[3], nu = theta[4], loss = best$value,
    p_fall = approx(skt_z, cdf, xout = (0 - theta[1]) / theta[2], rule = 2)$y
  )
}

## ---- The national model: Model 7 on all sales ----

national <- fit_hpar(frames[["All sales"]], names(model7))
observed <- frames[["All sales"]] |>
  select(quarter, growth) |>
  filter(!is.na(growth))

## Quantiles by target quarter (four quarters after the predictors), sorted
## where the fitted quantiles cross (rearrangement)
quantiles <- national$fitted |>
  mutate(target = quarter %m+% months(3 * horizon)) |>
  arrange(target, tau) |>
  mutate(q_sorted = sort(q), .by = target)
crossing <- quantiles |>
  summarise(crossed = any(q != q_sorted), .by = target) |>
  summarise(n = sum(crossed), of = n())
distribution <- quantiles |>
  select(target, tau, q_sorted) |>
  nest(.by = target) |>
  mutate(fit = map(data, \(d) fit_skewed_t(d$q_sorted))) |>
  unnest(fit) |>
  select(-data)
## The fitted 5th percentile and median as estimated (Chart 1), and the
## distance between them after sorting (Chart 2)
risk <- quantiles |>
  select(target, tau, q, q_sorted) |>
  pivot_wider(names_from = tau, values_from = c(q, q_sorted)) |>
  select(target, q05 = q_0.05, q50 = q_0.5, s05 = q_sorted_0.05, s50 = q_sorted_0.5) |>
  mutate(distance_to_tail = s50 - s05) |>
  left_join(distribution |> select(target, p_fall), join_by(target)) |>
  left_join(observed |> rename(target = quarter), join_by(target))
tick("National model and the skewed t")

## Chart 1: each group's contribution to the fitted 5th percentile, its
## coefficients times the standardised predictors
coef05 <- national$coefs |>
  filter(tau == 0.05) |>
  select(term, estimate)
contributions <- national$z |>
  select(quarter, all_of(names(model7))) |>
  pivot_longer(-quarter, names_to = "term", values_to = "z") |>
  left_join(coef05, join_by(term)) |>
  mutate(group = model7[term]) |>
  summarise(value = sum(estimate * z), .by = c(quarter, group)) |>
  bind_rows(
    national$z |> distinct(quarter) |> mutate(group = "Constant", value = coef05$estimate[coef05$term == "(Intercept)"])
  ) |>
  mutate(target = quarter %m+% months(3 * horizon))

## ---- Chart 3: model A for each region and decile ----

chart3 <- map(set_names(all_series[-1]), \(s) fit_hpar(frames[[s]], model_a, tau = 0.05)) |>
  imap(\(f, s) f$coefs |> mutate(series = s, n = f$n, pseudo_r2 = f$pseudo_r2[[1]])) |>
  list_rbind() |>
  mutate(split = if_else(str_starts(series, "Decile"), "Price deciles of £/m²", "Regions"))
tick("Chart 3")

## ---- Checks ----

cli::cat_line("\n==== Checks ====")
cli::cat_line(str_glue(
  "Price per m²: {psqm_sales} EPC-matched sales and {ppd_sales} Price Paid sales to {format(last_complete %m-% months(1), '%B %Y')}; ",
  "quarterly index {format(min(prices$quarter))} to {format(last_quarter)}."
))
cli::cat_line(str_glue(
  "National model: {national$n} quarters of predictors, {format(national$sample[1])} to {format(national$sample[2])} ",
  "(outcomes to {format(national$sample[2] %m+% months(12))}); fitted quantiles cross in {crossing$n} of {crossing$of} quarters."
))
cli::cat_line(str_glue("Hits below the fitted 5th percentile in the sample: {sum(risk$growth < risk$q05, na.rm = TRUE)} of {sum(!is.na(risk$growth))}."))
cli::cat_line("Pseudo R², by quantile: ", str_flatten_comma(str_c(names(national$pseudo_r2), " ", round(national$pseudo_r2, 2))))
cli::cat_line("Skewed t fit, root mean squared distance to the five quantiles (pp): ", round(sqrt(mean(distribution$loss / 5)), 3))

## ---- The coefficients beside the post's ----

stars <- \(p) case_when(p < 0.01 ~ "***", p < 0.05 ~ "**", p < 0.1 ~ "*", .default = "")
post_stars <- \(n) str_dup("*", n)
cli::cat_line("\n==== Model 7, pp of growth a year ahead per standard deviation: replication (post's Table 1) ====")
table1 <- national$coefs |>
  filter(tau %in% c(0.05, 0.5)) |>
  mutate(value = str_c(scales::number(estimate, accuracy = 0.1), stars(p))) |>
  select(term, tau, value) |>
  pivot_wider(names_from = tau, values_from = value, names_prefix = "q") |>
  left_join(post_table1, join_by(term)) |>
  mutate(
    predictor = predictor_labels[term],
    `5th` = str_c(q0.05, "  (", q05, post_stars(stars05), ")"),
    Median = str_c(q0.5, "  (", q50, post_stars(stars50), ")")
  ) |>
  select(predictor, `5th`, Median)
print(table1, n = Inf)

## ---- Chart 1 beside the post's ----

num <- \(x, accuracy = 0.1) scales::number(x, accuracy = accuracy, style_negative = "hyphen")
qlab <- \(d) str_c(year(d), " Q", quarter(d))
chart1_compare <- risk |>
  select(target, q05, growth) |>
  inner_join(post_chart1 |> rename(target = quarter, post = q05), join_by(target))
cli::cat_line(str_glue(
  "\n==== Chart 1: the fitted 5th percentile, replication against the post's line, {qlab(min(chart1_compare$target))} to ",
  "{qlab(max(chart1_compare$target))}: correlation {num(cor(chart1_compare$q05, chart1_compare$post), 0.01)} ===="
))
episodes <- tribble(
  ~episode, ~from, ~to,
  "2000-02", "2000-01-01", "2002-12-31",
  "2008-10", "2008-01-01", "2010-12-31",
  "2017-19", "2017-01-01", "2019-12-31",
  "2020-21", "2020-01-01", "2021-12-31",
  "2022-25", "2022-01-01", "2025-03-31"
) |>
  mutate(across(c(from, to), as_date))
lowest <- \(d, col) d |> slice_min({{ col }}, n = 1, with_ties = FALSE) |> mutate(text = str_c(num({{ col }}), " in ", qlab(target))) |> pull(text)
episodes |>
  mutate(
    data = map2(from, to, \(a, b) chart1_compare |> filter(between(target, a, b))),
    Replication = map_chr(data, \(d) lowest(d, q05)),
    `The post` = map_chr(data, \(d) lowest(d, post)),
    `Observed growth` = map_chr(data, \(d) lowest(d, growth))
  ) |>
  select(episode, Replication, `The post`, `Observed growth`) |>
  print()
cli::cat_line("Contributions to the fitted 5th percentile at its lowest in each fall (pp):")
contributions |>
  filter(target %in% c(
    chart1_compare |> filter(year(target) %in% 2008:2010) |> slice_min(q05, n = 1) |> pull(target),
    risk |> filter(year(target) %in% 2022:2025) |> slice_min(q05, n = 1) |> pull(target)
  )) |>
  mutate(value = num(value), group = fct(group, levels = names(group_colours))) |>
  arrange(group) |>
  pivot_wider(names_from = group, values_from = value) |>
  mutate(target = qlab(target), quarter = NULL) |>
  print()

## ---- Chart 2: distance to tail and the probability of a fall ----

cli::cat_line("\n==== Chart 2: distance to tail (pp) and the probability of a fall (%), a year ahead ====")
episodes |>
  mutate(
    data = map2(from, to, \(a, b) risk |> filter(between(target, a, b))),
    `Largest distance to tail` = map_chr(data, \(d) d |> slice_max(distance_to_tail, n = 1) |> mutate(t = str_c(num(distance_to_tail), " in ", qlab(target))) |> pull(t)),
    `Highest probability of a fall` = map_chr(data, \(d) d |> slice_max(p_fall, n = 1) |> mutate(t = str_c(num(100 * p_fall, 1), "% in ", qlab(target))) |> pull(t)),
    `Quarters of falls` = map_int(data, \(d) sum(d$growth < 0, na.rm = TRUE))
  ) |>
  left_join(post_chart2_peaks, join_by(episode)) |>
  select(
    episode, `Largest distance to tail`, `The post's (about)` = post_dtt,
    `Highest probability of a fall`, `The post's (about, %)` = post_p_fall, `Quarters of falls`
  ) |>
  print()
calibration <- risk |>
  filter(!is.na(growth)) |>
  mutate(fell = growth < 0) |>
  summarise(p = mean(p_fall), n = n(), .by = fell)
cli::cat_line(str_glue(
  "Mean probability of a fall: {num(100 * calibration$p[calibration$fell], 1)}% in the {calibration$n[calibration$fell]} quarters whose prices fell, ",
  "{num(100 * calibration$p[!calibration$fell], 1)}% in the other {calibration$n[!calibration$fell]}."
))

## ---- Chart 3 beside the post's ----

cli::cat_line("\n==== Chart 3: model A at the 5th percentile, pp per standard deviation: replication (post) ====")
post_chart3_long <- post_chart3 |>
  pivot_longer(names(chart3_vars), names_to = "term", values_to = "post") |>
  mutate(post_significant = str_sub(significant, match(term, names(chart3_vars)), match(term, names(chart3_vars))) == "1") |>
  select(series = region, term, post, post_significant)
chart3 |>
  filter(term %in% names(chart3_vars)) |>
  left_join(post_chart3_long, join_by(series, term)) |>
  mutate(
    value = str_c(num(estimate), stars(p), if_else(is.na(post), "", str_c("  (", num(post), if_else(post_significant, "*", ""), ")"))),
    term = chart3_vars[term]
  ) |>
  select(split, series, term, value, pseudo_r2) |>
  pivot_wider(names_from = term, values_from = value) |>
  mutate(pseudo_r2 = num(pseudo_r2, 0.01)) |>
  print(n = Inf)
cli::cat_line("(the post's bars: * solid, i.e. significant; its significance level is not stated)")

## ---- Beyond the post's data: the year ahead ----

cli::cat_line("\n==== Forecasts from the latest predictors: annual growth to the quarter shown ====")
latest <- risk |>
  filter(target > last_quarter) |>
  left_join(quantiles |> filter(tau == 0.05) |> select(target, origin = quarter), join_by(target))
latest |>
  mutate(
    `Predictors of` = qlab(origin),
    `Growth to` = qlab(target),
    `5th percentile` = num(s05),
    Median = num(s50),
    `Probability of a fall` = str_c(num(100 * p_fall, 1), "%")
  ) |>
  select(`Predictors of`, `Growth to`, `5th percentile`, Median, `Probability of a fall`) |>
  print()
cli::cat_line("Contributions to the latest 5th percentile (pp), by predictor:")
national$z |>
  filter(quarter == max(latest$origin)) |>
  select(all_of(names(model7))) |>
  pivot_longer(everything(), names_to = "term", values_to = "z") |>
  left_join(coef05, join_by(term)) |>
  mutate(contribution = estimate * z, predictor = predictor_labels[term]) |>
  arrange(contribution) |>
  mutate(across(c(z, estimate, contribution), num)) |>
  select(predictor, `standard deviations` = z, coefficient = estimate, contribution) |>
  print(n = Inf)

## ---- Figures ----

save_png <- function(p, file) {
  ggsave(
    file.path(out_dir, file),
    p,
    width = graph_px[["width"]] / graph_res,
    height = graph_px[["height"]] / graph_res,
    units = "in",
    dpi = graph_res,
    bg = "white"
  )
}
## Bars at mid-quarter, at the quarter forecast (the post's convention: a
## quarter's value comes from the predictors of a year before)
mid_quarter <- \(q) q + days(45)
year_axis <- scale_x_date(
  breaks = as_date(str_c(seq(2000, 2025, 5), "-01-01")),
  date_labels = "%Y",
  expand = expansion(mult = 0.01)
)
## The quarters whose prices fell on a year before, shaded
fall_rects <- risk |>
  filter(growth < 0) |>
  mutate(xmin = target, xmax = target %m+% months(3))
fall_shading <- geom_rect(
  data = fall_rects,
  aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf),
  inherit.aes = FALSE,
  fill = "grey88"
)
data_end <- geom_vline(
  xintercept = last_quarter %m+% months(3),
  linetype = "dashed",
  colour = "grey45",
  linewidth = 0.3
)

## Chart 1
chart1_bars <- contributions |>
  mutate(group = fct(group, levels = names(group_colours)))
chart1_lines <- bind_rows(
  risk |> select(target, value = q05) |> mutate(line = "Fitted 5th percentile"),
  risk |> select(target, value = growth) |> filter(!is.na(value)) |> mutate(line = "Observed growth"),
  post_chart1 |> select(target = quarter, value = q05) |> filter(target >= min(risk$target)) |> mutate(line = "The post's 5th percentile (UK, its Chart 1)")
) |>
  mutate(line = fct(line, levels = c("Fitted 5th percentile", "Observed growth", "The post's 5th percentile (UK, its Chart 1)")))
p1 <- ggplot() +
  fall_shading +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_col(
    data = chart1_bars,
    aes(mid_quarter(target), value, fill = group),
    width = 70, position = "stack", colour = "white", linewidth = 0.15
  ) +
  geom_line(data = chart1_lines, aes(mid_quarter(target), value, colour = line, linetype = line, linewidth = line)) +
  data_end +
  scale_fill_manual(values = group_colours) +
  scale_colour_manual(values = c(line_colour, "grey45", line_colour)) +
  scale_linetype_manual(values = c("solid", "solid", "22")) +
  scale_linewidth_manual(values = c(0.7, 0.4, 0.5)) +
  year_axis +
  scale_y_continuous(labels = pct, breaks = seq(-30, 30, 5)) +
  labs(
    title = str_c(
      "Contributions to the fitted 5th percentile of annual growth a year ahead (the post's Model 7), median £/m² incl. stamp duty;\n",
      "grey: quarters of falling prices; dashed line: the end of the data, ", qlab(last_quarter), ", after which the values are forecasts"
    ),
    x = NULL, y = "Annual growth a year ahead", fill = NULL, colour = NULL, linetype = NULL, linewidth = NULL
  ) +
  ## One guide for the three line scales, so the lines share a single key
  guides(
    fill = guide_legend(nrow = 1, order = 1),
    colour = guide_legend(nrow = 1, order = 2),
    linetype = guide_legend(nrow = 1, order = 2),
    linewidth = guide_legend(nrow = 1, order = 2)
  ) +
  theme_paper() +
  theme(legend.position = "bottom", legend.box = "vertical", panel.grid.minor = element_blank())
save_png(p1, "Tail risk decomposition.png")

## Chart 2
panels2 <- c(
  distance_to_tail = "Distance to tail: the median less the 5th percentile (pp)",
  p_fall = "Probability that prices fall in the year ahead (%)"
)
chart2_plot <- risk |>
  mutate(p_fall = 100 * p_fall) |>
  select(target, all_of(names(panels2))) |>
  pivot_longer(-target, names_to = "measure", values_to = "value") |>
  mutate(panel = fct(unname(panels2[measure]), levels = unname(panels2)))
p2 <- ggplot(chart2_plot, aes(mid_quarter(target), value)) +
  fall_shading +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_line(colour = line_colour, linewidth = 0.6) +
  data_end +
  facet_wrap(vars(panel), nrow = 1, scales = "free_y") +
  year_axis +
  scale_y_continuous(expand = expansion(mult = c(0, 0.05)), limits = c(0, NA)) +
  labs(
    title = str_c(
      "A year ahead, from the skewed t fitted to the five quantiles; grey: quarters of falling prices;\n",
      "dashed line: the end of the data, ", qlab(last_quarter)
    ),
    x = NULL, y = NULL
  ) +
  theme_paper() +
  theme(panel.grid.minor = element_blank(), panel.spacing = unit(2, "lines"))
save_png(p2, "Distance to tail and probability of a fall.png")

## Chart 3
chart3_plot <- chart3 |>
  filter(term %in% names(chart3_vars)) |>
  left_join(post_chart3_long, join_by(series, term)) |>
  mutate(
    variable = fct(unname(chart3_vars[term]), levels = unname(chart3_vars)),
    significance = fct(if_else(p < 0.1, "Significant at 10%", "Not significant"), levels = c("Significant at 10%", "Not significant")),
    label = str_replace(series, "Yorkshire and The Humber", "Yorkshire and\nThe Humber") |>
      str_replace("East of England", "East of\nEngland") |>
      str_replace("^(North|South|East|West) (.+)$", "\\1\n\\2"),
    label = fct(label, levels = unique(label)),
    split = fct(split, levels = c("Regions", "Price deciles of £/m²"))
  )
dodge <- position_dodge(width = 0.8)
p3 <- ggplot(chart3_plot, aes(label, estimate, group = variable)) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_col(aes(fill = variable, alpha = significance), position = dodge, width = 0.75) +
  geom_point(
    data = \(d) filter(d, !is.na(post)),
    aes(y = post, shape = "The post (its Chart 3)"),
    position = dodge, size = 1.6, colour = line_colour, fill = "white", stroke = 0.6
  ) +
  facet_wrap(vars(split), ncol = 1, scales = "free_x") +
  scale_fill_manual(values = chart3_colours) +
  scale_alpha_manual(values = c("Significant at 10%" = 1, "Not significant" = 0.35)) +
  scale_shape_manual(values = c("The post (its Chart 3)" = 23)) +
  scale_y_continuous(breaks = seq(-10, 6, 2), labels = scales::label_number(style_negative = "minus")) +
  labs(
    title = "The 5th percentile of annual growth a year ahead (the post's regional model): coefficients, pp per standard deviation",
    x = NULL, y = "Percentage points", fill = NULL, alpha = NULL, shape = NULL
  ) +
  guides(fill = guide_legend(order = 1), alpha = guide_legend(order = 2, override.aes = list(fill = "grey30")), shape = guide_legend(order = 3)) +
  theme_paper() +
  theme(legend.position = "bottom", panel.grid.minor = element_blank(), panel.grid.major.x = element_blank())
save_png(p3, "Coefficients by region and price decile.png")
tick("Done")
