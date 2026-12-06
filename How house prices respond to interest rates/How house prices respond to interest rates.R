## Replicating "How house prices respond to interest rates depends on where
## they are in the country" (Walker, Bank Underground, 27 June 2023,
## https://bankunderground.co.uk/2023/06/27/how-house-prices-respond-to-interest-rates-depends-on-where-they-are-in-the-country/)
## on the price per square metre data of the travelling wave paper, "The
## housing cycle as a travelling wave of relative growth through the price
## distribution" (https://github.com/chris-beech-housing/Housing-Cycle-Travelling-Wave)
##
## The post: local projections (Jordà, 2005) of quarterly house prices in
## about 300 English Local Authorities on surprises in the 10-year gilt yield
## around monetary policy announcements (it doesn't say which, or whose
## surprises; it links to Swanson's method for the Federal Reserve, Journal
## of Monetary Economics, 2021), with Local Authority and time effects. The
## surprise is multiplied by two planning measures from
## Hilber and Vermeulen (2016), the refusal rate of major housing projects
## (1979-2008) and the share of developable land already built on in 1990,
## with controls for population and mortgage lending, so each area's response
## follows from its two planning measures. Chart 1 sets the median Local
## Authority against the least responsive tenth over eight quarters; Chart 2
## maps the responses (largest in London and the South East, smallest in the
## North); Charts 3 and 4 set them against the barriers to housing measure of
## the Indices of Deprivation 2019 and price growth since 2009.
##
## This script keeps the question the map asks, whether the response depends
## on where prices are, and asks it of the travelling wave paper's price
## deciles instead of planning measures. Its data (the Data folder beside this
## script, downloaded 2026-12-05) and choices, marked *:
##   - House prices: * the travelling wave paper's measure, the monthly median
##     £/m² including stamp duty of the EPC-matched sales in England and Wales
##     (create_monthly_median() of Main analysis.R on
##     Data/pp-stampduty-psqm.csv), for all sales and * each of its ten price
##     deciles (each month's sales ranked by £/m²); the quarterly mean of the
##     log medians, as the post's horizons are quarters.
##   - Surprises: the intraday change in the 10-year gilt yield (GB10YT=RR)
##     around every policy announcement in the Bank of England's UK Monetary
##     Policy Event-Study Database (Braun, Miranda-Agrippino and Saha,
##     Journal of Monetary Economics, 2024, and Staff Working Paper 1,050;
##     revised April 2026). Announcements are of two kinds: Monetary Policy
##     Committee decisions, whether Bank Rate changed or not, and press
##     conferences (before 2015 the Inflation Report's, about a week after
##     the decision; since then half an hour after it). The surprise is how
##     far the yield moved, not the change in Bank Rate. Summed over each
##     quarter; a quarter without an announcement is zero. 1997 Q2 to 2026
##     Q1, the last quarter the database covers in full.
##   - Model: for h = 0 to 8 quarters, log price(t+h) - log price(t-1) on the
##     surprise in quarter t, four lags of the quarterly change in log price,
##     * the change in mortgage approvals for house purchase (number, Bank of
##     England LPMVTVU, Data/BoE credit) over the four quarters to t-1, and
##     quarter-of-year effects. Newey-West standard errors with h + 1 lags;
##     95% bands, as the post's.
##   - * Approvals enter as a control before the surprise only, since they
##     respond to it; and as an outcome, with the same projection.
##   - * Each series has its own regression, so there are no time effects and
##     each response is a level. The post's Chart 1 comparison, all sales
##     against the least responsive decile, is a regression of the gap between
##     their log prices: the movements they share drop out, as with the post's
##     time effects.
##   - Units: per 1 percentage point surprise, as the post. A quarter's
##     surprise has a standard deviation of about 5 basis points, so a typical
##     surprise moves prices by about a twentieth of these numbers.
##   - * Checks of the choices, one at a time: without the approvals control;
##     the value of approvals (LPMB3C2, from October 1997) as the control;
##     MPC decisions only; without 2009 Q1, the largest surprise; and
##     without 2008-09. Each for all sales, the lowest and highest deciles
##     and the gap between those two (a regression of the gap, as Chart 1).
##   - Not kept: the planning measures, population, the deprivation index,
##     growth since 2009 (Charts 3 and 4) and the hiking cycles.
##   - Tried and left out: the wave as a control, the travelling wave paper's
##     wave peak (the log-odds position of the fastest-growing 10% of 317
##     price quantiles, as run_kappa() of Main analysis.R) with the predictive
##     smoothing of create_monthly_median(), at the month before each
##     quarter, so it holds no price after the surprise. It correlates -0.07
##     with the surprises and barely moves anything: all sales -20.5 and
##     -14.8 after four and eight quarters (-20.2 and -12.1 without it); the
##     lowest less the highest decile -9.2 and -26.3 (-8.8 and -26.7), and -28.7
##     and -52.3 without 2008-09 (-29.5 and -54.5).
##   - The post's numbers: Chart 1's line and 95% band read off its image by
##     eye (to about ±0.5 pp).
##
## Code: tidyverse throughout, except the regressions (lm(), and Newey-West
## standard errors from sandwich), which are base R because the tidyverse has
## no equivalent.
##
## HOW TO RUN
##   From a fresh R session: source this file (RStudio). It takes about
##   10 seconds and 6 GB of memory.
##
## OUTPUTS
##   In the Figures folder beside this script, 2400 x 1736 px like
##   every figure of the travelling wave paper:
##     All sales against the least responsive decile.png  the post's Chart 1
##     Response by price decile.png                       Chart 2, by decile
##     Response of mortgage approvals.png                 approvals
##   Tables printed to the console: the checks of the data, Chart 1 beside the
##   post's, the responses by decile, the checks of the choices and the
##   response of approvals.
##
## RESULTS ON 2026-12-05, data to September 2026 (the post's values in
## brackets)
##   Checks. 24,669,145 EPC-matched sales; prices 1995 Q1 to 2026 Q3. 421
##     announcements (305 MPC decisions, 116 press conferences); two have no
##     10-year gilt change (11 January 2001; 5 November 2020, 08:00) and
##     count as zero. 116 quarters
##     of surprises, 1997 Q2 to 2026 Q1: standard deviation 5.3 bp, largest
##     -26.1 bp (2009 Q1). Each regression has 110 to 116 quarters. The
##     surprises correlate 0.31 with approvals growth over the year before
##     (0.18 without 2008-09): the largest came after a year in which
##     approvals fell by 100 log points, to about a third of their level.
##   Chart 1. All sales less decile 10, the highest and least responsive:
##     -3.8% on impact (-11.4), -8.2% after four quarters (-14.8), -15.4%
##     after seven (-12.0), -11.3% after eight (-13.0). The post's size,
##     reached more slowly, but the 95% band includes zero at every horizon.
##     The band widens from 11 to 44 points, as the outcome is the change
##     over a longer stretch; the post's stays 14 to 18 points wide. The post
##     doesn't say how it computed its band; standard errors that count its
##     300 or so areas as separate evidence, when they share one surprise
##     each quarter, would make it narrower and flatter.
##   Chart 2, by decile. Every decile falls, most after three to five
##     quarters, and the fall shrinks as price rises: on average over the
##     nine horizons -16.8% in decile 1 (the lowest), -13.9% in decile 5,
##     -2.5% in decile 10. Decile 10 is back to zero after six quarters and
##     decile 9 after seven, while decile 1 is still -23.3% after eight. No
##     decile's response is significant at 95% (standard errors 4 to 22 pp).
##     The post's map has roughly the reverse order: London and the South
##     East, the highest-priced areas, respond most.
##   Checks of the choices, after four and eight quarters. The levels rest on
##     2009: all sales -20.2 and -12.1 as above, -9.3 and -2.7 without 2009
##     Q1, +8.0 and +15.1 without 2008-09 (the highest decile +22.5 and +32.4).
##     Without the approvals control all sales fall half as much after four
##     quarters (-10.8), as the surprises are linked to past approvals growth,
##     which is followed by price growth. The order holds: the lowest less
##     the highest decile is negative in every variant, -8.8 and -26.7 as above,
##     -27.2 and -36.1 without the control, -12.6 and -34.6 with the value of
##     approvals, -20.7 and -30.5 with MPC decisions only, -23.0 and
##     -45.2 without 2009 Q1, -29.5 and -54.5 without 2008-09; significant at
##     5% after eight quarters only in the last two.
##   Approvals. They fall after a surprise (-46.8% on impact, -37.4% after
##     eight quarters), but their band spans about ±100%.

library(tidyverse)
library(slider) # create_monthly_median() of Main analysis.R smooths with it
library(readxl) # the surprises come as a spreadsheet
library(sandwich) # NeweyWest(): standard errors robust to overlapping outcomes

options(scipen = 100, width = 200, pillar.sigfig = 4, lifecycle_verbosity = "warning")

setwd("/Users/chrisbeech/Documents/UK housing analysis")

## ---- Settings ----

post_dir <- "Bank of England replication/How house prices respond to interest rates"
data_dir <- file.path(post_dir, "Data")
out_dir <- file.path(post_dir, "Figures")
psqm_path <- "Data/pp-stampduty-psqm.csv" # the travelling wave paper's EPC-matched sales, £/m² incl. stamp duty
surprises_path <- file.path(data_dir, "measuring-monetary-policy-in-the-uk-the-ukmpesd.xlsx")
approvals_path <- "Data/BoE credit/LPMVTVU.csv" # approvals for house purchase, number, monthly, from April 1993
approvals_value_path <- "Data/BoE credit/LPMB3C2.csv" # the same, value (£m), from October 1997: a check only

horizons <- 0:8 # quarters after the surprise, as the post's Chart 1
n_lags <- 4 # quarterly lags of the change in the outcome
last_surprise_quarter <- as_date("2026-01-01") # the database runs to 30 April 2026
z95 <- qnorm(0.975)

## The post's Chart 1: the median Local Authority less the least responsive
## decile, % per 1 pp surprise, and its 95% band, read off the image by eye
post_chart1 <- tibble(
  h = 0:8,
  response = c(-11.4, -13.1, -13.3, -11.5, -14.8, -14.8, -12.1, -12.0, -13.0),
  lower = c(-18.6, -21.0, -22.0, -18.9, -21.8, -22.7, -20.3, -19.1, -20.0),
  upper = c(-4.3, -5.0, -4.5, -4.3, -7.6, -6.9, -4.1, -4.9, -5.9)
)

line_colour <- "#0b0b0b"
band_colour <- "#2a78d6"
post_colour <- "#eb6834"

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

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

## ---- Data: the surprises ----

announcements <- read_excel(surprises_path, sheet = "surprises") |>
  select(Datetime, isMPC, gilt_10y = `GB10YT=RR`) |>
  mutate(quarter = floor_date(as_date(Datetime), "quarter"))
## A quarter's surprise: the sum of its announcements' (missing changes count
## as zero); quarters without an announcement are zero. isMPC marks the
## Monetary Policy Committee decisions, changed or not; the rest are press
## conferences: before 2015 the Inflation Report's, about a week after the
## decision; since 2015 half an hour after the decision, which comes with the
## Monetary Policy Report.
quarterly_surprises <- function(announcements) {
  announcements |>
    filter(quarter <= last_surprise_quarter) |>
    summarise(surprise = sum(gilt_10y, na.rm = TRUE), announcements = n(), .by = quarter) |>
    complete(
      quarter = seq(as_date("1997-04-01"), last_surprise_quarter, by = "quarter"),
      fill = list(surprise = 0, announcements = 0L)
    )
}
surprises <- quarterly_surprises(announcements)
## A check: the MPC decisions alone, without the press conferences
surprises_decisions <- quarterly_surprises(announcements |> filter(isMPC))

## ---- Data: mortgage approvals ----

## Quarterly sums of a monthly Bank of England series, complete quarters only.
## The file is as the Bank's database gives it: three title lines, then DATE
## and a column named by the code
read_approvals <- function(path) {
  code <- tools::file_path_sans_ext(basename(path)) # the series code names its column
  read_csv(path, skip = 3, col_types = "cd") |>
    mutate(quarter = floor_date(dmy(DATE), "quarter")) |>
    summarise(approvals = sum(.data[[code]]), months = n(), .by = quarter) |>
    filter(months == 3) |>
    select(quarter, approvals) |>
    arrange(quarter)
}
approvals <- read_approvals(approvals_path)
## A check: the value of approvals in place of their number
approvals_value <- read_approvals(approvals_value_path)

## ---- Data: house prices ----

## The travelling wave paper's measure: the monthly median £/m² incl. stamp
## duty of the EPC-matched sales, for all of them and each of its price deciles
## (each month's sales ranked by £/m²). As Main analysis.R, the month of the
## last Date of Transfer is dropped.
psqm <- read_csv(
  psqm_path,
  col_select = c(`Date of Transfer`, Price_inc_Stamp_Duty),
  show_col_types = FALSE
)
last_complete <- floor_date(max(psqm$`Date of Transfer`), "month")
psqm <- psqm |> filter(`Date of Transfer` < last_complete)
psqm_sales <- nrow(psqm)
psqm_monthly <- bind_rows(
  create_monthly_median(psqm, group_by_var = "quantile", n_quantiles = 1) |> mutate(series = "All sales"),
  create_monthly_median(psqm, group_by_var = "quantile", n_quantiles = 10) |> mutate(series = str_c("Decile ", quantile))
) |>
  select(series, Date, median_price)
rm(psqm)
invisible(gc())

## The quarterly index: the mean of the months' log medians, complete
## quarters only
prices <- psqm_monthly |>
  mutate(quarter = floor_date(Date, "quarter")) |>
  summarise(y = mean(log(median_price)), months = n(), .by = c(series, quarter)) |>
  filter(months == 3) |>
  select(series, quarter, y)
decile_names <- str_c("Decile ", 1:10)

## ---- Local projections ----

## Jordà's local projection of one quarterly log series (quarter, y) on the
## surprises: for each horizon h, y(t+h) - y(t-1) on the surprise in quarter
## t, n_lags lags of the quarterly change in y, the change in approvals over
## the four quarters to t-1 (approvals_control) and quarter-of-year effects.
## lm() fits it (base R: the tidyverse has no regression); NeweyWest() gives
## standard errors with h + 1 lags, as the outcomes of neighbouring quarters
## overlap. Returns % per 1 pp surprise, with the 95% band. For the checks:
## other surprises (surprises_q) or approvals (approvals_q), and quarters
## whose surprises are left out (drop).
local_projection <- function(
  d,
  approvals_control = TRUE,
  surprises_q = surprises,
  approvals_q = approvals,
  drop = NULL,
  at = horizons
) {
  d <- d |>
    select(quarter, y) |>
    arrange(quarter) |>
    left_join(surprises_q |> select(quarter, surprise), join_by(quarter)) |>
    left_join(approvals_q, join_by(quarter)) |>
    mutate(
      dy = y - lag(y),
      approvals_growth = lag(log(approvals / lag(approvals, 4))),
      season = fct(as.character(quarter(quarter)), levels = as.character(1:4))
    )
  lag_names <- str_c("dy_lag", seq_len(n_lags))
  d <- bind_cols(
    d,
    map(set_names(seq_len(n_lags), lag_names), \(k) lag(d$dy, k)) |> as_tibble()
  )
  rhs <- c("surprise", lag_names, if (approvals_control) "approvals_growth", "season")
  map(at, \(h) {
    sample <- d |>
      mutate(outcome = lead(y, h) - lag(y)) |>
      filter(!is.na(surprise), !quarter %in% drop)
    fit <- lm(reformulate(rhs, "outcome"), data = sample) # rows with a missing value are dropped
    se <- sqrt(NeweyWest(fit, lag = h + 1, prewhite = FALSE)["surprise", "surprise"])
    tibble(h, response = 100 * coef(fit)[["surprise"]], se = 100 * se, n = nobs(fit))
  }) |>
    list_rbind() |>
    mutate(lower = response - z95 * se, upper = response + z95 * se)
}

## Every series
by_series <- prices |>
  nest(.by = series) |>
  mutate(r = map(data, local_projection)) |>
  select(series, r) |>
  unnest(r)

## The least responsive decile: the smallest fall on average over the eight
## quarters, as the post's least responsive tenth
least_responsive <- by_series |>
  filter(series %in% decile_names) |>
  summarise(mean_response = mean(response), .by = series) |>
  slice_max(mean_response, n = 1) |>
  pull(series)

## Chart 1: all sales against the least responsive decile, the gap between
## their log prices
gap <- prices |>
  filter(series %in% c("All sales", least_responsive)) |>
  pivot_wider(names_from = series, values_from = y) |>
  mutate(y = `All sales` - .data[[least_responsive]]) |>
  select(quarter, y)
chart1 <- local_projection(gap)

## Mortgage approvals as the outcome (their own lags are the controls)
approvals_response <- approvals |>
  mutate(y = log(approvals)) |>
  local_projection(approvals_control = FALSE)

## ---- Checks of the choices: how much rests on 2009 ----

## All sales, the lowest and the highest deciles, and the gap between the
## lowest and the highest (a regression of the gap between their log
## prices, as Chart 1), after four and eight quarters, as above and with one
## choice changed at a time
crisis <- seq(as_date("2008-01-01"), as_date("2009-10-01"), by = "quarter")
price_series <- \(s) prices |> filter(series == s) |> select(quarter, y)
check_series <- list(
  `All sales` = price_series("All sales"),
  `Decile 1 (lowest)` = price_series("Decile 1"),
  `Decile 10 (highest)` = price_series("Decile 10"),
  `Lowest less highest` = prices |>
    filter(series %in% c("Decile 1", "Decile 10")) |>
    pivot_wider(names_from = series, values_from = y) |>
    mutate(y = `Decile 1` - `Decile 10`) |>
    select(quarter, y)
)
check_variants <- list(
  `As above` = list(),
  `Without the approvals control` = list(approvals_control = FALSE),
  `Value of approvals as the control (from 1999)` = list(approvals_q = approvals_value),
  `MPC decisions only` = list(surprises_q = surprises_decisions),
  `Without 2009 Q1` = list(drop = as_date("2009-01-01")),
  `Without 2008-09` = list(drop = crisis)
)
run_check <- function(variant, series) {
  exec(local_projection, check_series[[series]], !!!check_variants[[variant]], at = c(4, 8))
}
checks <- expand_grid(variant = names(check_variants), series = names(check_series)) |>
  mutate(
    r = map2(variant, series, run_check),
    variant = fct(variant, levels = names(check_variants)),
    series = fct(series, levels = names(check_series))
  ) |>
  unnest(r)

## ---- Checks ----

cli::cat_line("\nChecks")
cli::cat_line(str_glue(
  "  {psqm_sales} EPC-matched sales; prices {min(prices$quarter)} to {max(prices$quarter)}"
))
cli::cat_line(str_glue(
  "  {nrow(announcements)} announcements in the database ({sum(announcements$isMPC)} MPC decisions), ",
  "{sum(is.na(announcements$gilt_10y))} without a 10-year gilt change: ",
  "{str_flatten_comma(format(announcements$Datetime[is.na(announcements$gilt_10y)]))}"
))
cli::cat_line(str_glue(
  "  {nrow(surprises)} quarters of surprises, {min(surprises$quarter)} to {max(surprises$quarter)}; ",
  "standard deviation {round(100 * sd(surprises$surprise), 1)} bp, ",
  "largest {round(100 * min(surprises$surprise), 1)} bp to {round(100 * max(surprises$surprise), 1)} bp"
))
## The surprises against approvals growth over the year before each (the
## control, in log points x 100): surprises should be unrelated to it
surprise_approvals <- surprises |>
  left_join(
    approvals |>
      mutate(approvals_growth = lag(log(approvals / lag(approvals, 4)))) |>
      select(quarter, approvals_growth),
    join_by(quarter)
  )
correlation <- \(d) d |> summarise(r = cor(surprise, approvals_growth)) |> pull(r) |> round(2)
cli::cat_line(str_glue(
  "  Correlation of the surprise with approvals growth over the year before: ",
  "{correlation(surprise_approvals)}; without 2008-09 ",
  "{correlation(surprise_approvals |> filter(!quarter %in% crisis))}"
))
surprise_approvals |>
  slice_max(abs(surprise), n = 6) |>
  mutate(surprise_bp = round(100 * surprise, 1), approvals_growth = round(100 * approvals_growth)) |>
  select(quarter, announcements, surprise_bp, approvals_growth) |>
  print()
cli::cat_line(str_glue(
  "  Quarters in each regression, h = 0 to 8: {str_flatten_comma(chart1$n)}"
))

## ---- Chart 1 beside the post's ----

cli::cat_line(str_glue("\nChart 1: all sales less {least_responsive} (the least responsive), % per 1 pp surprise"))
chart1 |>
  left_join(post_chart1 |> select(h, post = response), join_by(h)) |>
  mutate(across(c(response, se, lower, upper), \(x) round(x, 1))) |>
  select(h, response, se, lower, upper, post) |>
  print()

## ---- Responses by decile ----

cli::cat_line("\nResponse by series, % per 1 pp surprise (standard error)")
table_cells <- function(r) {
  r |>
    mutate(cell = str_glue("{round(response, 1)} ({round(se, 1)})")) |>
    select(series, h, cell) |>
    pivot_wider(names_from = h, names_prefix = "h", values_from = cell)
}
by_series |>
  mutate(series = fct(series, levels = c("All sales", decile_names))) |>
  arrange(series) |>
  table_cells() |>
  print()
cli::cat_line("\nMean response over h = 0 to 8")
by_series |>
  summarise(mean_response = round(mean(response), 1), .by = series) |>
  arrange(mean_response) |>
  print()

cli::cat_line("\nChecks of the choices, % per 1 pp surprise (standard error) after 4 and 8 quarters")
checks |>
  mutate(cell = str_glue("{round(response, 1)} ({round(se, 1)})")) |>
  select(variant, series, h, cell, n) |>
  pivot_wider(names_from = h, names_prefix = "h", values_from = c(cell, n)) |>
  select(variant, series, after_4 = cell_h4, after_8 = cell_h8, quarters = n_h4) |>
  print(n = Inf)

cli::cat_line("\nMortgage approvals, % per 1 pp surprise")
approvals_response |>
  mutate(across(c(response, se, lower, upper), \(x) round(x, 1))) |>
  select(h, response, se, lower, upper) |>
  print()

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
quarter_axis <- scale_x_continuous(breaks = horizons, expand = expansion(mult = 0.02))

## Chart 1: the gap's response and band, with the post's line and band
chart1_labels <- c(
  replication = str_glue("All sales less {str_to_lower(least_responsive)}, the least responsive, this data"),
  post = "Median Local Authority less the least responsive decile, the post"
)
chart1_plot <- bind_rows(
  chart1 |> mutate(source = "replication"),
  post_chart1 |> mutate(source = "post")
) |>
  mutate(source = fct(source, levels = names(chart1_labels))) |>
  ggplot(aes(h, response)) +
  geom_hline(yintercept = 0, colour = "grey60", linewidth = 0.3) +
  geom_ribbon(aes(ymin = lower, ymax = upper, fill = source), alpha = 0.18) +
  geom_line(aes(colour = source, linetype = source), linewidth = 0.8) +
  scale_colour_manual(values = c(replication = line_colour, post = post_colour), labels = chart1_labels, name = NULL) +
  scale_fill_manual(values = c(replication = band_colour, post = post_colour), labels = chart1_labels, name = NULL) +
  scale_linetype_manual(values = c(replication = "solid", post = "dashed"), labels = chart1_labels, name = NULL) +
  quarter_axis +
  scale_y_continuous(labels = scales::label_number(suffix = "%")) +
  labs(x = "Quarters after the surprise", y = "Relative response to a 1 pp surprise") +
  guides(colour = guide_legend(ncol = 1), fill = guide_legend(ncol = 1), linetype = guide_legend(ncol = 1)) +
  theme_paper() +
  theme(legend.position = "bottom")
save_png(chart1_plot, "All sales against the least responsive decile.png")

## Chart 2 by decile: each decile's response at each horizon, RdBu with white
## at zero as the travelling wave paper's growth heat maps, numbers in the
## cells
fill_bound <- 5 * ceiling(max(abs(by_series$response)) / 5)
decile_plot <- by_series |>
  filter(series %in% decile_names) |>
  mutate(decile = parse_number(series)) |>
  ggplot(aes(h, decile, fill = response)) +
  geom_tile(colour = "white", linewidth = 0.4) +
  geom_text(aes(label = round(response)), size = label_size) +
  scale_fill_distiller(
    palette = "RdBu",
    direction = -1,
    limits = c(-fill_bound, fill_bound),
    labels = scales::label_number(suffix = "%"),
    name = "Response to a 1 pp surprise"
  ) +
  scale_x_continuous(breaks = horizons, expand = c(0, 0)) +
  scale_y_continuous(
    breaks = 1:10,
    labels = c("1 (lowest)", 2:9, "10 (highest)"),
    expand = c(0, 0)
  ) +
  labs(x = "Quarters after the surprise", y = "Price decile") +
  theme_paper() +
  theme(
    panel.grid = element_blank(),
    legend.position = "bottom",
    legend.key.width = unit(2.5, "cm"),
    legend.key.height = unit(0.25, "cm"),
    legend.title = element_text(vjust = 0.9)
  )
save_png(decile_plot, "Response by price decile.png")

## Approvals: the response and its band
approvals_plot <- approvals_response |>
  ggplot(aes(h, response)) +
  geom_hline(yintercept = 0, colour = "grey60", linewidth = 0.3) +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = band_colour, alpha = 0.18) +
  geom_line(colour = line_colour, linewidth = 0.8) +
  quarter_axis +
  scale_y_continuous(labels = scales::label_number(suffix = "%")) +
  labs(x = "Quarters after the surprise", y = "Response of approvals to a 1 pp surprise") +
  theme_paper()
save_png(approvals_plot, "Response of mortgage approvals.png")
