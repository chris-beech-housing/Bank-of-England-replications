## Replicating "House prices after the pandemic: what persisted and what
## changed" (Sanchez Pelayo and Harper, Bank Underground, 12 November 2026,
## https://bankunderground.co.uk/2026/11/12/house-prices-after-the-pandemic-what-persisted-and-what-changed/)
## on the price per square metre data of the travelling wave paper, "The
## housing cycle as a travelling wave of relative growth through the price
## distribution" (https://github.com/chris-beech-housing/Housing-Cycle-Travelling-Wave)
##
## The post extends Fazio and Harper, Bank of England Financial Stability Paper
## 49 (2022), to September 2025. Each month it regresses log price paid on
## property type, rooms, floor area, new build, region, Local Authority and
## output area groups; turns the fitted prices into a model-based house price
## index; and splits annual growth into the prices of property type and
## location, the mix of transactions, and other factors. This script reruns
## that on the travelling wave paper's EPC-matched sales,
## Data/pp-stampduty-psqm.csv: one sample and one model, with two dependent
## variables:
##
##   boe   y = log price paid, the post's.
##   psqm  y = log price per square metre including stamp duty, the
##         travelling wave paper's measure.
##
## After the travelling wave paper's five columns the file carries the
## model's characteristics: the price paid, floor area and rooms from the EPC
## match (Part 3 of PPD EPC price per sqm.R), and new build (Old/New) and the
## postcode's 2021 Output Area Classification (OAC) from 1. Match to
## geographies.R, which takes it from the ONS Postcode Directory. Adding them
## on 2026-11-27 left the five columns unchanged, byte for byte.
##
## Method, from the post and FSP 49 Box B; this script's own choices marked *:
##   - Sample: January 2010 to the last complete month; houses and flats,
##     category A; FSP 49 Table 1's cleaning (missing rooms imputed by the
##     rounded mean of the Local Authority's houses or flats; floor area
##     13-1,017 m2; rooms 1-20; price paid 200-50,000 GBP/m2; 4.64-100 m2 a
##     room) and * an OAC group known.
##   - Each month, OLS of y on property type (flat the reference), rooms (1 the
##     reference, 8 or more grouped), floor area (m2), new build and OAC group
##     (the most common in London the reference); * and Local Authority fixed
##     effects. * Region effects are the Local Authority effects averaged with
##     fixed weights (each Local Authority's share of its region's sales from
##     2010), so London is the reference region. Solved exactly by demeaning
##     within Local Authority; standard errors as lm().
##   - Index: each month's coefficients price the previous calendar year's
##     sales (each sale a combination of characteristics, weighted by its
##     share); the mean fitted price, January 2015 = 100, smoothed by a 3-month
##     moving average, then growth on a year earlier. * Sensitivity: the
##     previous month's sales instead (the post says "previous period").
##   - Decomposition: growth on a year earlier, ln P_t - ln P_(t-12), split
##     exactly into three switches from t-12 to t: the sales priced
##     (transaction mix); the type, Local Authority and OAC coefficients
##     (property type and location); the rest (other: the reference property,
##     a London flat with 1 room, old build, the reference OAC group; rooms;
##     floor area; new build). * Shapley values over the switches, scaled to
##     percentage growth and averaged over the post's periods and the months
##     beyond the post's data, October 2025 to the last complete month.
##
## Code: tidyverse throughout, except the numerical core (design(),
## fit_month(), price_parts(), shapley3()), which is base R matrix algebra
## because the tidyverse has no equivalent; its comments say what each step does.
##
## HOW TO RUN
##   From a fresh R session: source this file (RStudio). It takes about
##   2 minutes and 10 GB of memory.
##
## OUTPUTS
##   In the Figures folder beside this script, 2400 x 1736 px like
##   every figure of the travelling wave paper:
##     Model HPI growth vs ONS.png     the post's Chart 1
##     House over flat premia.png      Chart 2
##     Regional gap to London.png      Chart 3
##     Growth decomposition.png        Chart 4
##   Tables printed to the console: the cleaning, the lm() check, and each
##   chart's numbers beside the post's.
##
## RESULTS ON 2026-11-27, data to September 2026 (the post's values in
## brackets; those for Charts 1-3 read off its charts)
##   Checks. 13,122,618 matched sales from January 2010; the cleaning keeps
##     99.95%; rooms imputed for 16.2%. fit_month() equals lm() to 3e-12; the
##     decomposition adds up exactly. Adjusted R2 0.80-0.84 a month (boe),
##     0.69-0.78 (psqm).
##   Chart 1. Both indices track the ONS HPI for England and Wales
##     (correlation 0.88 boe, 0.87 psqm; mean gap 1.7 pp) and, as in the post,
##     boe falls further in the unwind: Dec 2023 -6.5% against ONS -3.2%
##     (-6.3% against -2.7%); psqm -3.6%.
##   Chart 2. Premia, boe | psqm, Jan 2020 / Dec 2021 / Sep 2025 / Sep 2026:
##     detached 0.397 / 0.471 / 0.498 / 0.538 | 0.360 / 0.429 / 0.462 / 0.511
##       (0.365 / 0.43 / 0.46)
##     semi     0.229 / 0.282 / 0.329 / 0.361 | 0.217 / 0.271 / 0.320 / 0.355
##       (0.205 / 0.255 / 0.305)
##     terraced 0.105 / 0.152 / 0.203 / 0.233 | 0.096 / 0.142 / 0.198 / 0.229
##       (0.085 / 0.135 / 0.19)
##     boe runs 0.01-0.04 above the post's levels and psqm within 0.02 of
##     them; both rise by about 0.10 to Sep 2025, as the post's do: the 2021
##     step held, and the premia rose again from 2025 and are still rising.
##   Chart 3. Gap to London, change Jan 2016 - Sep 2025, boe / psqm (post):
##     North West +0.213 / +0.220 (+0.18), Wales +0.206 / +0.212 (+0.18), East
##     Midlands +0.161 / +0.170 (+0.14), West Midlands +0.159 / +0.170
##     (+0.135), Yorkshire +0.148 / +0.156 (+0.11), South West +0.108 / +0.116
##     (+0.10), East +0.079 / +0.083 (+0.07), North East +0.075 / +0.079
##     (+0.03), South East +0.043 / +0.048 (+0.045). The post's order but for
##     the last two; levels 1.6-1.9 times the post's (South East -0.70 against
##     -0.40): these compare whole Local Authorities like for like, while the
##     post's region dummies probably sit beside a classification of Local
##     Authorities (as in FSP 49) that takes up much of London's premium.
##   Chart 4. Average growth (%) = property type and location + transaction
##     mix + other, boe | psqm (post):
##       Pandemic boom   8.5 = 3.8 + 2.1 + 2.6 |  6.9 = 3.7 + 0.7 + 2.5  (8.1 = 4.4 + 1.4 + 2.3)
##       Unwind         -2.2 = 0.7 - 2.4 - 0.5 | -0.8 = 0.8 - 0.6 - 1.0  (-1.8 = 0.4 - 2.1 - 0.1)
##       Recovery        2.3 = 1.4 + 0.8 + 0.2 |  3.0 = 1.3 + 0.8 + 0.9  (3.7 = 3.0 + 1.6 - 0.9)
##       Beyond the post's data, Oct 2025 - Sep 2026:
##                       0.4 = 5.0 + 0.2 - 4.9 |  0.3 = 5.1 - 0.4 - 4.4
##     As in the post, the unwind's fall is the mix of sales; per m2 the mix
##     matters much less, as a change in the size of the homes sold moves the
##     average price far more than the average price per m2. The recovery is
##     weaker than the post's, perhaps because its 2025 data were less
##     complete (it warns of late registrations). The last period's offsetting
##     bars are real: like for like, London flats (the reference property)
##     fell 5.1% a year and houses outside London rose 1.2% (psqm -4.9% and
##     +2.1%). With the previous month's sales as the basket the unwind
##     becomes +0.2% with no mix effect, so the post, like FSP 49, weights by
##     the previous year's sales.

library(tidyverse)
library(slider)
library(ggrepel)

options(scipen = 100, width = 200, pillar.sigfig = 7) # tables show their rounded values in full

setwd("/Users/chrisbeech/Documents/UK housing analysis")

## ---- Settings ----

psqm_path <- "Data/pp-stampduty-psqm.csv"
hpi_path <- "Data/UK-HPI-full-file-2026-09.csv" # HM Land Registry, Sep 2026 release
hpi_area <- "England and Wales"
out_dir <- "Bank of England replication/House prices after the pandemic/Figures"

first_month <- as_date("2010-01-01")
index_base <- as_date("2015-01-01")
check_month <- as_date("2020-06-01") # refitted with lm() as a check
post_end <- as_date("2025-09-01") # the post's last month

## The two dependent variables, as the charts label them
versions <- c(
  boe = "Price paid",
  psqm = "£/m² incl. stamp duty"
)

## The post's periods (its Chart 4), and the months beyond the post's data, to
## the last complete month (filled in below)
periods <- tibble(
  period = c("Pandemic boom", "Unwind", "Recovery", "Beyond the post's data"),
  from = as_date(c("2020-01-01", "2023-01-01", "2025-01-01", "2025-10-01")),
  to = as_date(c("2022-12-01", "2024-12-01", "2025-09-01", NA))
)

## The post's numbers: Chart 4's are printed on it; the others are read off
## Charts 2 and 3, to about 0.01
post_decomposition <- tibble(
  period = c("Pandemic boom", "Unwind", "Recovery"),
  total = c(8.1, -1.8, 3.7),
  type_location = c(4.4, 0.4, 3.0),
  mix = c(1.4, -2.1, 1.6),
  other = c(2.3, -0.1, -0.9)
)
post_premia <- tibble(
  term = rep(c("D", "S", "T"), 3),
  month = as_date(rep(c("2020-01-01", "2021-12-01", "2025-09-01"), each = 3)),
  post = c(0.365, 0.205, 0.085, 0.43, 0.255, 0.135, 0.46, 0.305, 0.19)
)
post_gaps <- tibble(
  region = c(
    "South East", "East of England", "South West", "West Midlands", "Wales",
    "North West", "Yorkshire and The Humber", "East Midlands", "North East"
  ),
  jan_2016 = c(-0.40, -0.475, -0.51, -0.75, -0.85, -0.87, -0.83, -0.86, -0.87),
  sep_2025 = c(-0.355, -0.405, -0.41, -0.615, -0.67, -0.69, -0.72, -0.72, -0.84)
)

## Number formats for the console and the charts
fmt_count <- scales::label_comma()
fmt_share <- scales::label_percent(accuracy = 0.01)
fmt_sci <- scales::label_scientific(digits = 2)
fmt_1dp <- scales::label_number(accuracy = 0.1)
fmt_growth <- scales::label_percent(accuracy = 0.1, scale = 1) # values already in per cent

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

## ---- Definitions from Main analysis.R, without running it ----

## Evaluates only the top-level assignments of the names given, as
## load_main_analysis()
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

## The travelling wave paper's theme, figure size, text size, region order
## and labels
load_defs(
  "Main analysis.R",
  c("theme_paper", "graph_px", "graph_res", "label_size", "regions", "category_labels")
)

## ---- Months ----

## As Main analysis.R: drop the month of the last Date of Transfer in the full
## Price Paid Data, the only month still too incomplete to use
last_complete <- read_csv(
  "Data/pp-stampduty.csv",
  col_select = `Date of Transfer`,
  show_col_types = FALSE
) |>
  pull(`Date of Transfer`) |>
  max() |>
  floor_date("month")
last_month <- last_complete %m-% months(1)
periods <- periods |> mutate(to = coalesce(to, last_month))
all_months <- seq(first_month, last_month, by = "month")

## ---- Data ----

## The travelling wave paper's sales from first_month to the last complete
## month, with the characteristics the model needs
sales <- read_csv(
  psqm_path,
  col_select = c(
    `Date of Transfer`, `Local Authority`, Region, `Property Type`, Price_inc_Stamp_Duty,
    Price, tfarea, numberrooms, `Old/New`, oac21ind
  ),
  col_types = cols(
    `Date of Transfer` = col_date(),
    Price_inc_Stamp_Duty = col_double(),
    Price = col_double(),
    tfarea = col_double(),
    numberrooms = col_double(),
    .default = col_character()
  )
) |>
  rename(
    date = `Date of Transfer`,
    la = `Local Authority`,
    region = Region,
    type = `Property Type`,
    psqm_sd = Price_inc_Stamp_Duty,
    price = Price,
    rooms = numberrooms,
    oldnew = `Old/New`
  ) |>
  filter(date >= first_month, date < last_complete) |>
  mutate(month = floor_date(date, "month"))

la_levels <- sales |>
  distinct(la) |>
  arrange(la) |>
  pull(la)
n_la <- length(la_levels)
la_region <- sales |> distinct(la, region)
stopifnot(
  nrow(la_region) == n_la,
  setequal(la_region$region, regions),
  all(sales$oldnew %in% c("Y", "N"))
)
cli::cat_line("\n", str_glue(
  "Sample, {format(first_month, '%b %Y')} to {format(last_month, '%b %Y')}: ",
  "{fmt_count(nrow(sales))} matched sales in {n_la} Local Authorities"
))

## FSP 49 Table 1's cleaning, after imputing missing rooms by the rounded mean
## of the Local Authority's houses or flats, then an OAC group known. Each sale
## is dropped by the first rule it fails, in this order (case_when() takes the
## first match)
sales <- sales |>
  mutate(house = type != "F", rooms_imputed = is.na(rooms)) |>
  mutate(
    rooms = if_else(rooms_imputed, round(mean(rooms, na.rm = TRUE)), rooms),
    .by = c(la, house)
  )
cli::cat_line("\n", str_glue("Rooms imputed: {fmt_share(mean(sales$rooms_imputed))} of matched sales"))

rules <- c(
  small_floor = "Floor area below 13 m2",
  large_floor = "Floor area above 1,017 m2",
  no_rooms = "Rooms 0 or missing",
  many_rooms = "Rooms above 20",
  cheap = "Below 200 GBP/m2",
  dear = "Above 50,000 GBP/m2",
  small_rooms = "Below 4.64 m2 a room",
  large_rooms = "Above 100 m2 a room",
  no_oac = "No OAC group (postcode not in ONSPD)"
)
sales <- sales |>
  mutate(
    dropped_by = case_when(
      tfarea < 13 ~ rules[["small_floor"]],
      tfarea > 1017 ~ rules[["large_floor"]],
      is.na(rooms) | rooms == 0 ~ rules[["no_rooms"]],
      rooms > 20 ~ rules[["many_rooms"]],
      price / tfarea < 200 ~ rules[["cheap"]],
      price / tfarea > 50000 ~ rules[["dear"]],
      tfarea / rooms < 4.64 ~ rules[["small_rooms"]],
      tfarea / rooms > 100 ~ rules[["large_rooms"]],
      is.na(oac21ind) ~ rules[["no_oac"]]
    )
  )
cleaning_log <- tibble(rule = c("Matched sales", unname(rules), "Remaining")) |>
  left_join(sales |> count(dropped_by, name = "dropped"), by = join_by(rule == dropped_by)) |>
  mutate(
    sales = case_when(
      rule == "Matched sales" ~ nrow(sales),
      rule == "Remaining" ~ sum(is.na(sales$dropped_by)),
      .default = -coalesce(dropped, 0L)
    ),
    share = fmt_share(abs(sales) / first(sales))
  ) |>
  select(rule, sales, share)
cli::cat_line("\n", "Cleaning (FSP 49 Table 1, then an OAC group known):")
print(cleaning_log, n = Inf)
sales <- sales |>
  filter(is.na(dropped_by)) |>
  select(-dropped_by)

## Codes for the regressions: each category's position in its levels (fct()
## stops if any value is not among them)
type_levels <- c("F", "D", "S", "T") # flat the reference
sales <- sales |>
  mutate(
    type_i = as.integer(fct(type, levels = type_levels)),
    la_i = as.integer(fct(la, levels = la_levels)),
    rooms_band = pmin(as.integer(rooms), 8L), # 8 or more grouped
    new = as.numeric(oldnew == "Y"),
    oac = str_sub(oac21ind, 1, 2)
  )
oac_ref <- sales |>
  filter(region == "London") |>
  count(oac) |>
  slice_max(n, n = 1, with_ties = FALSE) |>
  pull(oac)
oac_levels <- c(
  oac_ref,
  sales |>
    distinct(oac) |>
    filter(oac != oac_ref) |>
    arrange(oac) |>
    pull(oac)
)
sales <- sales |> mutate(oac_i = as.integer(fct(oac, levels = oac_levels)))
cli::cat_line("\n", str_glue("OAC 2021 groups: {length(oac_levels)}; reference (most common in London): {oac_ref}"))

## One sample and one model; only the dependent variable differs (the two
## tibbles share every other column)
data_by_version <- list(
  boe = sales |> mutate(y = log(price)),
  psqm = sales |> mutate(y = log(psqm_sd))
)

## ---- Monthly regressions ----

## The regressors' names, in design()'s column order
term_names <- c(
  "D", "S", "T", str_c("rooms", 2:7), "rooms8+", "floor", "new", str_c("oac", oac_levels[-1])
)

## The regressors as a matrix (base R): dummies for type, rooms 2 to 8+ and
## OAC group (outer() compares each sale's code with each level), plus floor
## area and new build
design <- function(m) {
  X <- cbind(
    m$type_i == 2L,
    m$type_i == 3L,
    m$type_i == 4L,
    outer(m$rooms_band, 2:8, "=="),
    m$tfarea,
    m$new,
    outer(m$oac_i, seq_along(oac_levels)[-1], "==")
  )
  storage.mode(X) <- "double"
  colnames(X) <- term_names
  X
}

## OLS of y on X with Local Authority fixed effects, in base R matrix algebra:
## subtract each Local Authority's means from y and X (rowsum() sums by Local
## Authority), then solve the normal equations (crossprod() is X'X). The same
## coefficients and standard errors as lm(y ~ X + factor(la)), in a fraction
## of the time. Columns collinear with the fixed effects that month (found by
## qr()) get NA. A Local Authority's effect is its intercept: a flat with every
## other regressor at zero.
fit_month <- function(y, X, la, n_la) {
  n_g <- tabulate(la, n_la)
  present <- which(n_g > 0)
  g <- match(la, present)
  ng <- n_g[present]
  y_bar <- as.vector(rowsum(y, g, reorder = TRUE)) / ng
  X_bar <- rowsum(X, g, reorder = TRUE) / ng
  yt <- y - y_bar[g]
  Xt <- X - X_bar[g, , drop = FALSE]
  q <- qr(Xt, tol = 1e-9)
  keep <- sort(q$pivot[seq_len(q$rank)])
  Xk <- Xt[, keep, drop = FALSE]
  XtX_inv <- chol2inv(chol(crossprod(Xk)))
  b_k <- drop(XtX_inv %*% crossprod(Xk, yt))
  e <- yt - drop(Xk %*% b_k)
  df <- length(y) - length(keep) - length(present)
  s2 <- sum(e^2) / df
  b <- se <- rep(NA_real_, ncol(X))
  b[keep] <- b_k
  se[keep] <- sqrt(diag(XtX_inv) * s2)
  la_eff <- rep(NA_real_, n_la)
  la_eff[present] <- y_bar - drop(X_bar %*% replace_na(b, 0))
  list(
    coefs = tibble(term = colnames(X), est = b, se = se),
    la_effects = tibble(la_i = seq_len(n_la), effect = la_eff),
    n = length(y),
    adj_r2 = 1 - s2 / (sum((y - mean(y))^2) / (length(y) - 1))
  )
}

## Every month's regression, one per row of a nested tibble. Gaps (a term or
## Local Authority with no sales that month) are filled from the nearest
## month for pricing. Region effects are fixed-weight means of the Local
## Authority effects; alpha is the reference property's (London's). B and L
## are the filled coefficients and Local Authority effects as matrices,
## months in rows, for price_parts()
fit_all <- function(d) {
  fits <- d |>
    select(month, y, type_i, la_i, rooms_band, tfarea, new, oac_i) |>
    arrange(month) |>
    nest(.by = month) |>
    mutate(fit = map(data, \(m) fit_month(m$y, design(m), m$la_i, n_la)), .keep = "unused")
  stopifnot(length(fits$month) == length(all_months), all(fits$month == all_months))

  coefs <- fits |>
    mutate(coefs = map(fit, "coefs"), .keep = "unused") |>
    unnest(coefs) |>
    mutate(est_filled = est) |>
    fill(est_filled, .direction = "downup", .by = term)
  la_effects <- fits |>
    mutate(la_effects = map(fit, "la_effects"), .keep = "unused") |>
    unnest(la_effects) |>
    mutate(effect_filled = effect) |>
    fill(effect_filled, .direction = "downup", .by = la_i)

  weights <- d |>
    count(la_i, region) |>
    mutate(w = n / sum(n), .by = region)
  region_effects <- la_effects |>
    inner_join(weights, by = join_by(la_i)) |>
    summarise(effect = sum(w * effect_filled), .by = c(month, region))

  list(
    months = fits$month,
    coefs = coefs,
    region_effects = region_effects,
    alpha = region_effects |>
      filter(region == "London") |>
      arrange(month) |>
      pull(effect),
    B = coefs |>
      select(month, term, est_filled) |>
      pivot_wider(names_from = term, values_from = est_filled) |>
      select(all_of(term_names)) |>
      as.matrix(),
    L = la_effects |>
      select(month, la_i, effect_filled) |>
      pivot_wider(names_from = la_i, values_from = effect_filled) |>
      select(all_of(as.character(seq_len(n_la)))) |>
      as.matrix(),
    gaps = c(coefficients = sum(is.na(coefs$est)), la_months = sum(is.na(la_effects$effect))),
    stats = fits |> mutate(n = map_int(fit, "n"), adj_r2 = map_dbl(fit, "adj_r2"), .keep = "unused")
  )
}

## The same month refitted with lm() (broom::tidy() names the matrix's columns
## X<term>)
lm_check <- function(d) {
  m <- d |> filter(month == check_month)
  X <- design(m)
  ours <- fit_month(m$y, X, m$la_i, n_la)$coefs |> filter(!is.na(est))
  both <- broom::tidy(lm(m$y ~ X + factor(m$la_i))) |>
    mutate(term = str_remove(term, "^X")) |>
    inner_join(ours, by = join_by(term))
  stopifnot(nrow(both) == nrow(ours))
  c(
    max_diff_coefficient = max(abs(both$estimate - both$est)),
    max_diff_se = max(abs(both$std.error - both$se))
  )
}

## ---- Index and decomposition ----

## The fitted log price paid (or log £/m² incl. stamp duty) of each sale in
## basket b at month i's coefficients, in two parts (base R indexing, for
## speed: each sale's codes pick its coefficients): property type and location
## (type, Local Authority relative to the reference, OAC group) and other (the
## reference property, rooms, floor area, new build)
price_parts <- function(b, fit, i) {
  cf <- fit$B[i, ]
  alpha <- fit$alpha[[i]]
  list(
    tl = c(0, cf[c("D", "S", "T")])[b$type_i] +
      fit$L[i, b$la_i] - alpha +
      c(0, cf[str_c("oac", oac_levels[-1])])[b$oac_i],
    o = alpha +
      c(0, cf[c(str_c("rooms", 2:7), "rooms8+")])[b$rooms_band] +
      cf[["floor"]] * b$tfarea +
      cf[["new"]] * b$new
  )
}

log_mean_exp <- function(x) log(mean(exp(x)))

## Shapley values of three switches, v[basket, type and location, other]
## (1 at t-12, 2 at t): the mean of each switch's effect over the six orders
## in which the three can be made
shapley3 <- function(v) {
  c(
    mix = (2 * (v[2, 1, 1] - v[1, 1, 1]) + (v[2, 2, 1] - v[1, 2, 1]) +
      (v[2, 1, 2] - v[1, 1, 2]) + 2 * (v[2, 2, 2] - v[1, 2, 2])) / 6,
    type_location = (2 * (v[1, 2, 1] - v[1, 1, 1]) + (v[2, 2, 1] - v[2, 1, 1]) +
      (v[1, 2, 2] - v[1, 1, 2]) + 2 * (v[2, 2, 2] - v[2, 1, 2])) / 6,
    other = (2 * (v[1, 1, 2] - v[1, 1, 1]) + (v[2, 1, 2] - v[2, 1, 1]) +
      (v[1, 2, 2] - v[1, 2, 1]) + 2 * (v[2, 2, 2] - v[2, 2, 1])) / 6
  )
}

## The sales in each basket, a named list of tibbles: by calendar year (each
## month's basket is the year before) or by month (the month before)
basket_cols <- c("type_i", "la_i", "oac_i", "rooms_band", "tfarea", "new")
make_baskets <- function(d, basket) {
  d |>
    mutate(key = if (basket == "year") as.character(year(month)) else as.character(month)) |>
    select(key, all_of(basket_cols)) |>
    nest(.by = key) |>
    deframe()
}
basket_key <- function(m, basket) {
  if (basket == "year") as.character(year(m) - 1L) else as.character(m %m-% months(1))
}

## The model index (each month's coefficients pricing the basket) and the
## decomposition of its growth on a year earlier
run_index <- function(d, fit, basket = c("year", "month")) {
  basket <- match.arg(basket)
  baskets <- make_baskets(d, basket)
  ms <- fit$months
  # One month's row; anything not computed (no basket yet) stays NA
  month_row <- function(P = NA_real_, total = NA_real_, mix = NA_real_, type_location = NA_real_, other = NA_real_) {
    tibble(P, total, mix, type_location, other)
  }
  rows <- map(seq_along(ms), \(i) {
    b1 <- baskets[[basket_key(ms[i], basket)]]
    b0 <- if (i > 12) baskets[[basket_key(ms[i - 12], basket)]]
    if (is.null(b1)) {
      return(month_row())
    }
    p11 <- price_parts(b1, fit, i)
    P <- exp(log_mean_exp(p11$tl + p11$o))
    if (is.null(b0)) {
      return(month_row(P = P))
    }
    j <- i - 12L
    p10 <- price_parts(b1, fit, j) # this year's basket, last year's prices
    p01 <- price_parts(b0, fit, i) # last year's basket, this year's prices
    p00 <- price_parts(b0, fit, j)
    v <- array(NA_real_, c(2, 2, 2))
    v[1, 1, 1] <- log_mean_exp(p00$tl + p00$o)
    v[1, 2, 1] <- log_mean_exp(p01$tl + p00$o)
    v[1, 1, 2] <- log_mean_exp(p00$tl + p01$o)
    v[1, 2, 2] <- log_mean_exp(p01$tl + p01$o)
    v[2, 1, 1] <- log_mean_exp(p10$tl + p10$o)
    v[2, 2, 1] <- log_mean_exp(p11$tl + p10$o)
    v[2, 1, 2] <- log_mean_exp(p10$tl + p11$o)
    v[2, 2, 2] <- log_mean_exp(p11$tl + p11$o)
    phi <- shapley3(v)
    month_row(
      P = P,
      total = v[2, 2, 2] - v[1, 1, 1],
      mix = phi[["mix"]],
      type_location = phi[["type_location"]],
      other = phi[["other"]]
    )
  }) |>
    list_rbind()
  tibble(month = ms) |>
    bind_cols(rows) |>
    mutate(
      index = 100 * P / P[month == index_base],
      smoothed = slide_dbl(index, mean, .before = 2, .complete = TRUE),
      growth = 100 * expm1(total),
      growth_smoothed = 100 * (smoothed / lag(smoothed, 12) - 1),
      scale = if_else(abs(total) > 1e-12, growth / total, 100),
      c_mix = mix * scale,
      c_type_location = type_location * scale,
      c_other = other * scale
    ) |>
    select(-scale)
}

## Means over the periods, in per cent and percentage points
period_means <- function(ix) {
  periods |>
    mutate(stats = map2(from, to, \(f, t) {
      ix |>
        filter(month >= f, month <= t) |>
        summarise(
          months = n(),
          total = mean(growth),
          type_location = mean(c_type_location),
          mix = mean(c_mix),
          other = mean(c_other),
          smoothed = mean(growth_smoothed)
        )
    })) |>
    unnest(stats) |>
    select(-from, -to)
}

## ---- Run ----

res <- map(set_names(names(versions)), \(v) {
  t0 <- Sys.time()
  d <- data_by_version[[v]]
  fit <- fit_all(d)
  out <- c(
    fit,
    list(
      index = run_index(d, fit, "year"),
      index_month = run_index(d, fit, "month"),
      check = lm_check(d)
    )
  )
  message(str_glue("{v}: regressions, index and decomposition in {format(round(Sys.time() - t0, 1))}"))
  out
})

ons <- read_csv(hpi_path, col_select = c(Date, RegionName, `12m%Change`), show_col_types = FALSE) |>
  filter(RegionName == hpi_area) |>
  mutate(month = dmy(Date), yoy = `12m%Change`, .keep = "none")
stopifnot(nrow(ons) > 0)

## ---- Checks ----

cli::cat_line("\n", "Checks")
walk(names(versions), \(v) {
  r <- res[[v]]
  dec_error <- r$index |>
    filter(!is.na(total)) |>
    summarise(e = max(abs(mix + type_location + other - total))) |>
    pull(e)
  cli::cat_line("  ", str_glue(
    "{v}: lm() check in {format(check_month, '%b %Y')}: max |difference| coefficient ",
    "{fmt_sci(r$check[['max_diff_coefficient']])}, SE {fmt_sci(r$check[['max_diff_se']])}; ",
    "decomposition max |error| {fmt_sci(dec_error)}; filled: {r$gaps[['coefficients']]} coefficients, ",
    "{r$gaps[['la_months']]} Local Authority months"
  ))
})

cli::cat_line("\n", "Monthly sales (the same for both) and adjusted R2, means by year")
map(names(versions), \(v) res[[v]]$stats |> mutate(version = v)) |>
  list_rbind() |>
  mutate(year = year(month)) |>
  summarise(n = round(mean(n)), adj_r2 = round(mean(adj_r2), 3), .by = c(year, version)) |>
  pivot_wider(names_from = version, values_from = adj_r2, names_prefix = "adj_r2_") |>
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

## The starts of the post's periods (dotted), and its last month (dashed)
marks <- periods |>
  filter(from <= post_end) |>
  select(x = from, label = period)
period_marks <- function() {
  list(
    geom_vline(
      data = marks, aes(xintercept = x),
      linetype = "dotted", linewidth = 0.5, colour = "grey15"
    ),
    geom_text(
      data = marks, aes(x = x, y = Inf, label = label), inherit.aes = FALSE,
      hjust = -0.05, vjust = 1.5, size = label_size, colour = "grey15"
    ),
    geom_vline(xintercept = post_end, linetype = "dashed", linewidth = 0.3, colour = "grey55")
  )
}
end_note <- "Dashed line: September 2025, the post's last month."
version_factor <- function(v) fct(unname(versions[v]), levels = unname(versions))

## Chart 1: model index growth (3-month smoothed) and the ONS HPI
series_labels <- c(
  boe = "Model HPI, price paid",
  psqm = "Model HPI, £/m² incl. stamp duty",
  ons = str_c("ONS UK HPI, ", hpi_area)
)
fig1 <- bind_rows(
  res$boe$index |>
    select(month, yoy = growth_smoothed) |>
    mutate(series = series_labels[["boe"]]),
  res$psqm$index |>
    select(month, yoy = growth_smoothed) |>
    mutate(series = series_labels[["psqm"]]),
  ons |>
    filter(month <= last_month) |>
    mutate(series = series_labels[["ons"]])
) |>
  filter(month >= as_date("2012-01-01"), !is.na(yoy)) |>
  mutate(series = fct(series, levels = unname(series_labels)))
p1 <- ggplot(fig1, aes(month, yoy, colour = series)) +
  geom_hline(yintercept = 0, linewidth = 0.3, colour = "grey50") +
  period_marks() +
  geom_line(linewidth = 0.6) +
  scale_colour_manual(values = set_names(c("#2a78d6", "#eb6834", "grey15"), series_labels)) +
  scale_x_date(date_breaks = "2 years", date_labels = "%Y") +
  labs(
    x = NULL,
    y = "Per cent on a year earlier",
    colour = NULL,
    title = "Model-based and ONS house price growth relative to 12 months earlier (model: 3-month smoothed index)",
    caption = end_note
  ) +
  theme_paper() +
  theme(legend.position = "bottom")
save_png(p1, "Model HPI growth vs ONS.png")

## Chart 2: house-over-flat premia, 3-month averages with 95% intervals
premia <- map(names(versions), \(v) {
  res[[v]]$coefs |>
    filter(term %in% c("D", "S", "T")) |>
    mutate(version = v)
}) |>
  list_rbind() |>
  mutate(lo = est - qnorm(0.975) * se, hi = est + qnorm(0.975) * se) |>
  arrange(version, term, month) |>
  mutate(
    across(c(est, lo, hi), \(x) slide_dbl(x, mean, .before = 2, .complete = TRUE), .names = "{.col}3"),
    .by = c(version, term)
  ) |>
  mutate(
    version_label = version_factor(version),
    type_label = fct(unname(category_labels[term]), levels = unname(category_labels[c("D", "S", "T")]))
  )
type_colours <- set_names(c("#2a78d6", "#eb6834", "#1baf7a"), levels(premia$type_label))
p2 <- ggplot(
  premia |> filter(month >= as_date("2020-01-01")),
  aes(month, est3, colour = type_label, fill = type_label)
) +
  period_marks() +
  geom_ribbon(aes(ymin = lo3, ymax = hi3), alpha = 0.25, colour = NA) +
  geom_line(linewidth = 0.6) +
  facet_wrap(vars(version_label), axes = "all_y") + # one vertical scale, labelled on both panels
  scale_colour_manual(values = type_colours, aesthetics = c("colour", "fill")) +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  labs(
    x = NULL,
    y = "House-over-flat premium (log points, 3-month average)",
    colour = NULL,
    fill = NULL,
    title = "Estimated house-over-flat premia, relative to otherwise similar flats",
    caption = end_note
  ) +
  theme_paper() +
  theme(legend.position = "bottom")
save_png(p2, "House over flat premia.png")

## Chart 3: regional gaps to London, 3-month averages
gaps <- map(names(versions), \(v) res[[v]]$region_effects |> mutate(version = v)) |>
  list_rbind() |>
  mutate(gap = effect - effect[region == "London"], .by = c(version, month)) |>
  filter(region != "London") |>
  arrange(version, region, month) |>
  mutate(gap3 = slide_dbl(gap, mean, .before = 2, .complete = TRUE), .by = c(version, region))
fig3 <- gaps |>
  filter(month >= as_date("2016-01-01")) |>
  mutate(version_label = version_factor(version), region = fct(region, levels = regions[-1]))
ends <- fig3 |> filter(month == max(month))
p3 <- ggplot(fig3, aes(month, gap3, colour = region)) +
  period_marks() +
  geom_line(linewidth = 0.6) +
  geom_text_repel(
    data = ends,
    aes(label = category_labels[as.character(region)]),
    hjust = 0,
    direction = "y",
    nudge_x = 120,
    xlim = c(as.numeric(max(fig3$month)) + 60, NA),
    min.segment.length = 0,
    segment.colour = "grey75",
    segment.size = 0.3,
    size = label_size,
    seed = 1,
    show.legend = FALSE
  ) +
  facet_wrap(vars(version_label), axes = "all_y") + # one vertical scale, labelled on both panels
  scale_x_date(
    breaks = as_date(str_c(seq(2016, 2026, 2), "-01-01")),
    date_labels = "%Y",
    expand = expansion(mult = c(0.02, 0.2))
  ) +
  guides(colour = "none") +
  labs(
    x = NULL,
    y = "Gap to London (log points, 3-month average)",
    title = "Estimated regional price gap relative to otherwise similar properties in London",
    caption = end_note
  ) +
  theme_paper()
save_png(p3, "Regional gap to London.png")

## Chart 4: the decomposition of average annual growth
components <- c(
  type_location = "Property type and location",
  mix = "Transaction mix",
  other = "Other factors"
)
period_labels <- periods |>
  mutate(label = as.character(str_glue("{period}\n{format(from, '%b %Y')} to {format(to, '%b %Y')}"))) |>
  select(period, label) |>
  deframe()
decomposition <- map(names(versions), \(v) period_means(res[[v]]$index) |> mutate(version = v)) |>
  list_rbind() |>
  mutate(
    version_label = version_factor(version),
    period_label = fct(unname(period_labels[period]), levels = unname(period_labels))
  )
fig4 <- decomposition |>
  pivot_longer(all_of(names(components)), names_to = "component") |>
  mutate(component = fct(unname(components[component]), levels = unname(components)))
## Total growth labelled beyond the end of the bars on its side of zero
decomposition <- decomposition |>
  left_join(
    fig4 |>
      summarise(top = sum(pmax(value, 0)), bottom = sum(pmin(value, 0)), .by = c(version_label, period_label)),
    by = join_by(version_label, period_label)
  ) |>
  mutate(label_y = if_else(total >= 0, pmax(top, total) + 0.3, pmin(bottom, total) - 0.3))
p4 <- ggplot(fig4, aes(period_label, value, fill = component)) +
  geom_hline(yintercept = 0, linewidth = 0.3, colour = "grey50") +
  geom_col(width = 0.6) +
  geom_text(
    aes(label = if_else(abs(value) >= 0.35, fmt_1dp(value), "")),
    position = position_stack(vjust = 0.5),
    size = label_size,
    colour = "white"
  ) +
  geom_line(
    data = decomposition, aes(period_label, total, group = 1), inherit.aes = FALSE,
    linetype = "dashed", colour = "grey15"
  ) +
  geom_point(data = decomposition, aes(period_label, total), inherit.aes = FALSE, size = 2.2, colour = "grey15") +
  geom_text(
    data = decomposition,
    aes(period_label, label_y, label = fmt_growth(total), vjust = if_else(total >= 0, 0, 1)),
    inherit.aes = FALSE,
    size = label_size,
    fontface = "bold"
  ) +
  facet_wrap(vars(version_label)) +
  scale_fill_manual(values = set_names(c("#2a78d6", "#eb6834", "#1baf7a"), components)) +
  labs(
    x = NULL,
    y = "Contributions to average annual growth (percentage points)",
    fill = NULL,
    title = "Contributions to average annual model-based growth; points and labels: total growth"
  ) +
  theme_paper() +
  theme(legend.position = "bottom")
save_png(p4, "Growth decomposition.png")

## ---- Beside the post ----

round_numbers <- function(d, digits = 3) d |> mutate(across(where(is.double), \(x) round(x, digits)))

cli::cat_line("\n", "Chart 2: house-over-flat premia (3-month averages, log points)")
premia |>
  filter(month %in% c(post_premia$month, last_month)) |>
  select(version, month, term, est3) |>
  pivot_wider(names_from = version, values_from = est3) |>
  left_join(post_premia, by = join_by(month, term)) |>
  mutate(term = unname(category_labels[term])) |>
  arrange(month) |>
  round_numbers() |>
  print(n = Inf)

cli::cat_line("\n", "Chart 3: gap to London (3-month averages, log points); change from Jan 2016 to Sep 2025")
gaps |>
  filter(month %in% as_date(c("2016-01-01", "2025-09-01"))) |>
  mutate(when = if_else(month == as_date("2016-01-01"), "2016", "2025")) |>
  select(version, region, when, gap3) |>
  pivot_wider(names_from = c(version, when), values_from = gap3) |>
  left_join(post_gaps, by = join_by(region)) |>
  mutate(
    boe_change = boe_2025 - boe_2016,
    psqm_change = psqm_2025 - psqm_2016,
    post_change = sep_2025 - jan_2016
  ) |>
  arrange(fct(region, levels = regions[-1])) |>
  select(region, boe_2016, boe_2025, boe_change, psqm_change, post_2016 = jan_2016, post_2025 = sep_2025, post_change) |>
  round_numbers() |>
  print(n = Inf)

cli::cat_line("\n", "Chart 4: average annual growth (%) and contributions (pp); 'smoothed' is Chart 1's line")
bind_rows(
  decomposition |> select(version, period, months, total, type_location, mix, other, smoothed),
  post_decomposition |> mutate(version = "post")
) |>
  arrange(fct(period, levels = periods$period), version) |>
  round_numbers(2) |>
  print(n = Inf)

## Like-for-like growth on a year earlier of a segment of sales (keep: a
## filter condition), priced as the index is (the segment's sales in the
## previous calendar year): behind the split between "other" (the reference
## property, a London flat) and "property type and location" (everything
## relative to it)
segment_growth <- function(d, fit, keep) {
  baskets <- make_baskets(filter(d, {{ keep }}), "year")
  map_dbl(seq_along(fit$months), \(i) {
    b <- baskets[[basket_key(fit$months[i], "year")]]
    if (i <= 12 || is.null(b)) {
      return(NA_real_)
    }
    p1 <- price_parts(b, fit, i)
    p0 <- price_parts(b, fit, i - 12L)
    100 * expm1(log_mean_exp(p1$tl + p1$o) - log_mean_exp(p0$tl + p0$o))
  })
}
segments <- map(names(versions), \(v) {
  d <- data_by_version[[v]]
  tibble(
    version = v,
    month = res[[v]]$months,
    `London flats` = segment_growth(d, res[[v]], type == "F" & region == "London"),
    `Houses outside London` = segment_growth(d, res[[v]], type != "F" & region != "London")
  )
}) |>
  list_rbind() |>
  pivot_longer(c(`London flats`, `Houses outside London`), names_to = "segment", values_to = "growth")
cli::cat_line("\n", "Like-for-like growth on a year earlier (%): London flats and houses outside London")
periods |>
  mutate(stats = map2(from, to, \(f, t) {
    segments |>
      filter(month >= f, month <= t) |>
      summarise(growth = mean(growth), .by = c(version, segment))
  })) |>
  unnest(stats) |>
  select(period, version, segment, growth) |>
  pivot_wider(names_from = c(version, segment), values_from = growth) |>
  round_numbers(2) |>
  print(n = Inf)

cli::cat_line("\n", "Sensitivity: basket = the previous month's sales")
map(names(versions), \(v) period_means(res[[v]]$index_month) |> mutate(version = v)) |>
  list_rbind() |>
  select(version, period, total, type_location, mix, other) |>
  round_numbers(2) |>
  print(n = Inf)

cli::cat_line("\n", "Chart 1: model growth (3-month smoothed index) against the ONS HPI, to the post's last month and to the last complete month")
map(names(versions), \(v) {
  res[[v]]$index |>
    select(month, model = growth_smoothed) |>
    mutate(version = v)
}) |>
  list_rbind() |>
  inner_join(ons, by = join_by(month)) |>
  filter(!is.na(model)) |>
  cross_join(tibble(to = c(post_end, last_month))) |>
  filter(month <= to) |>
  summarise(
    from = min(month),
    correlation = cor(model, yoy),
    mean_abs_gap = mean(abs(model - yoy)),
    model_dec_2023 = model[month == as_date("2023-12-01")],
    ons_dec_2023 = yoy[month == as_date("2023-12-01")],
    .by = c(version, to)
  ) |>
  relocate(from, .before = to) |>
  round_numbers(2) |>
  print(n = Inf)
