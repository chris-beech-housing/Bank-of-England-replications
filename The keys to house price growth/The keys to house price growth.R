## Replicating "The keys to house price growth" (Hantzsche and Jeanes, Bank
## Underground, 13 November 2025,
## https://bankunderground.co.uk/2025/11/13/the-keys-to-house-price-growth/)
## on the official house price index and on the price per square metre data
## of the travelling wave paper, "The housing cycle as a travelling wave of
## relative growth through the price distribution"
## (https://github.com/chris-beech-housing/Housing-Cycle-Travelling-Wave)
##
## The post sets out the Bank of England staff's model of UK house prices, an
## error-correction model after Auterson (2014, OBR Working Paper 6). In the
## short run, real house price growth moves with real household disposable
## income growth and the change in average new-mortgage rates; in the long
## run, real house prices settle at a level set by household resources (real
## income and the wage share of income), the level of mortgage rates and
## housing supply (the housing stock divided by the population). It is
## estimated on 1991-2023 and allows for the 1997 change of monetary policy
## regime. Chart 1 splits annual real house price growth since 1995 into the
## drivers' contributions and a residual; Chart 2 the change in real house
## prices since 2021 Q3. In the text, a 100 basis point rise in Bank Rate,
## passed one for one into mortgage rates, lowers house prices by 2.5%, fully
## realised after three years, and higher mortgage rates may have kept real
## house prices nearly 10% lower than had rates not moved.
##
## The post names no data and gives no coefficients. This script's data,
## quarterly and UK-wide (the Data folder beside this script, downloaded
## 2026-11-28), and its choices, marked *:
##   - House prices: UK HPI, United Kingdom (Data/UK-HPI-full-file-2026-09.csv),
##     the quarterly mean of the log average price: the ONS's seasonally
##     adjusted series from 2005, chained onto the quarterly series before
##     (the index is quarterly before 2005), * seasonally adjusted by STL;
##     deflated by the households' consumption deflator (ONS YBFS), as in
##     Auterson (2014). Its annual growth matches the line of the post's
##     Chart 1 (correlation 0.99) and its level the line of Chart 2 (within
##     0.1 pp to 2022 Q2), so this is the post's measure.
##   - Real income: * real household disposable income (ONS NRJR) per head of
##     the population (ONS EBAQ); the wage share: compensation of employees
##     (ONS ROYI) over gross disposable income (ONS RPHQ); both households and
##     NPISH. The post's "Real income" bars are both together. A check uses
##     wages and salaries alone (ONS ROYJ, downloaded 2026-11-28), without
##     employers' social contributions.
##   - Mortgage rate: the Bank's effective rate on new secured lending to
##     households (CFMBJ95) from 2004; * before, the standard variable rate
##     (IUMTLMV from 1995; the Bank's historical series via FRED, HVMRUKQ,
##     before) less its 2004 gap to the new-lending rate, 1.19 pp. Bank Rate
##     (IUMABEDR) splits it into Bank Rate and the spread over it.
##   - Supply: the UK dwelling stock (MHCLG Live Table 101 to 2001; ONS
##     "Dwelling stock by tenure, UK" from 2002), * interpolated log-linearly
##     between its dates and carried forward from March 2024 at its 2019-24
##     growth, over the population.
##   - Model: OLS on 1991 Q1-2023 Q4 of
##       dp_t = c + a p_(t-1) + b_y y_(t-1) + b_w w_(t-1) + b_r r_(t-1) + b_h h_(t-1)
##              + g_y dy_t + g_r dr_t + f dp_(t-1) + e_t
##     with p log real house price, y log real income per head, w log wage
##     share, r the mortgage rate (%), h log dwellings per head. * The lagged
##     growth term is not in the post's text but its bars need it: fitted to
##     them on these data, the post's model has f = 0.66 (below). * The 1997
##     regime enters only as a check (a step in the intercept from 1997 Q2):
##     on these data it is insignificant and takes the model away from the
##     post's bars.
##   - Contributions: each driver's change since 1990 Q4 passed through the
##     model's lag polynomials; the residual is the rest (the shocks, the
##     starting disequilibrium and the constant). Chart 1 shows their changes
##     on a year earlier, Chart 2 their changes since 2021 Q3.
##   - The post's charts are read off its two images, pixel by pixel
##     (the Post charts folder beside this script). * The model its bars
##     imply on these data: the lag polynomials that best turn this script's
##     drivers into its income, supply and mortgage-rate bars, in both charts.
##   - The travelling wave paper's measure: the monthly median £/m² including
##     stamp duty of the EPC-matched sales in England and Wales
##     (create_monthly_median() of Main analysis.R on
##     Data/pp-stampduty-psqm.csv), quarterly mean of logs, STL, the same
##     deflator; estimated from 1995 Q3, as the data start in 1995.
##   - Beyond the post's data: Chart 2 to 2026 Q2, the model re-estimated to
##     2026 Q2, the mortgage rate split into Bank Rate and the spread (the
##     post's text), how much the rate effect depends on the sample and the
##     index, and the same model for each price decile of the travelling wave
##     paper's measure: do the national keys explain the travelling wave?
##   - * Credit: the post's model with the quantity of credit added, mortgage
##     approvals for house purchase per dwelling (Data/BoE credit/LPMVTVU.csv,
##     from April 1993), last quarter's level in the long run; both versions
##     fitted on 1994 Q1-2023 Q4; Granger tests for which way approvals and
##     prices lead. Then the flow of lending: the
##     value of approvals (LPMB3C2, from October 1997) plus Help to Buy equity
##     loans, as Credit vs median prices.R adds them, per dwelling in real
##     terms; and its parts other than the price, the number of approvals and
##     the loan-to-value (average loan over the UK HPI's average price); all
##     fitted on 1998 Q1-2023 Q4.
##
## Code: tidyverse throughout, except the numerical core, which is base R
## because the tidyverse has no equivalent: lm(), the seasonal adjustment
## (stl()), the lag-polynomial recursion (stats::filter()), the delta method
## and coefficient draws (vcov(), chol()), and the fit of the post's bars
## (optim()); comments say what each does.
##
## HOW TO RUN
##   From a fresh R session: source this file (RStudio). It takes about 20
##   seconds and 9 GB of memory at its peak (the price per m² sales).
##
## OUTPUTS
##   In the Figures folder beside this script, 2400 x 1736 px like
##   every figure of the travelling wave paper:
##     Keys to house price growth Chart 1.png         the post's Chart 1
##     Keys to house price growth Chart 2.png         its Chart 2, to 2026 Q2
##     Keys to house price growth rate response.png   a 100 bp rise
##     Keys to house price growth Bank Rate.png       Bank Rate and the spread
##     Keys to house price growth price deciles.png   the travelling wave
##     Keys to house price growth credit.png          with mortgage approvals
##   Tables printed to the console: the checks, the coefficients beside those
##   the post's bars imply, each chart's numbers beside the post's, the rate
##   effect's sensitivity, the credit test and the deciles.
##
## RESULTS ON 2026-11-28 (ONS data to 2026 Q2, UK HPI and price per m² data
## to September 2026; the post's values in brackets, read off its charts)
##   Checks. Real UK HPI growth matches the post's Chart 1 line (correlation
##     0.990, RMSE 0.96 pp over its 121 quarters); its change since 2021 Q3
##     is within 0.1 pp of Chart 2 to 2022 Q2 and 1.1 pp lower in 2025 Q1
##     (-6.5% against -5.4%), as the UK HPI and the deflator have since been
##     revised. The bars read off add up to the post's lines within 0.23 pp
##     on average (Chart 2: 0.06; at most 2.2, at the steepest points of
##     2008-09). The contributions add up exactly. Breusch-Godfrey(4) p 0.35;
##     the bounds test of cointegration is inconclusive at 5% (F 3.52 and t
##     -3.05 against I(1) bounds 4.01 and -3.99), F on the 10% bound.
##   The model, 1991-2023 (implied by the post's bars on these data):
##     adjustment -0.082 a quarter, t -3.05 (-0.057); lagged growth 0.59, t
##     8.7 (0.67); long run: real income per head 1.9, s.e. 0.5 (1.7), wage
##     share 2.6, s.e. 0.7 (2.3), dwellings per head -3.4, s.e. 3.2 (-0.8),
##     mortgage rate -3.3% a point, s.e. 2.4 (-2.7). The 1997 step: +0.013,
##     t 1.54, and the rate effect becomes -4.2% after three years.
##   A 100 bp rise: -3.2% after three years (the text: -2.5%; its bars:
##     -2.7%), 90% band -7.3% to +0.4%; -1.3% after one year, -2.6% after two.
##     The sample and the index matter more than the specification: from 1995
##     Q3 -5.2%; England and Wales (Land Registry based) from 1995 Q3 -9.1%;
##     the travelling wave paper's £/m² from 1995 Q3 -8.1%; the standard
##     variable rate throughout -1.9%; real income in total -6.5%; to 2026 Q2
##     -4.0%; the wage share on wages alone -4.0%.
##   Chart 1, period means of the contributions to annual growth (pp):
##     growth = real income + supply + mortgage rate + residual
##     1995-2007   7.5 = 7.2 - 1.3 + 0.6 + 1.0   (7.6 = 6.2 - 0.1 + 0.2 + 1.1)
##     2008-09    -9.4 = 1.4 - 0.6 - 0.4 - 9.8   (-9.3 = 0.5 + 0.1 - 1.5 - 7.9)
##     2010-19     2.0 = 0.6 - 0.1 + 1.1 + 0.4   (2.0 = 0.8 - 0.1 + 1.1 + 0.0)
##     2020-21     3.7 = 3.0 - 2.0 + 0.3 + 2.4   (3.9 = 1.5 - 0.7 + 0.0 + 3.0)
##     2022-25 Q1 -2.3 = 0.1 - 0.2 - 2.4 + 0.1   (-2.1 = 1.5 - 0.1 - 2.6 - 0.8)
##     Correlations with the post's bars, 121 quarters: real income 0.93,
##     supply 0.47, mortgage rate 0.74, residual 0.92. As in the post, income
##     drives the cycle, the residual the crash and the race for space.
##   Chart 2, since 2021 Q3, 2025 Q1 (%): -6.5 = income 0.7 + supply -0.1 +
##     mortgage rate -8.6 + residual 1.4 (-5.4 = 5.2 - 0.3 - 8.7 - 1.6). The
##     mortgage rate's drag bottoms at -8.9% in 2025 Q3: "nearly 10%". The
##     income offset is smaller: income per head contributes -2.6 (in these
##     data it fell in 2022-23 and was only 0.9% above its 2021 Q3 level in
##     2025 Q1), the wage share +3.3. Real income in total rose 4.3%, and
##     with it the post's bars fit Chart 2 better (income error 0.88 pp
##     against 2.65), but OLS cannot estimate that model sensibly (rate
##     effect -6.5%, adjustment t -1.5).
##   Bank Rate and the spread (pp of annual growth): in 2008 Q3-2009 Q4 the
##     widening spread took off 2.0 and Bank Rate added 1.9; in 2013-16 the
##     narrowing spread added 0.8; since 2021 Q3, Bank Rate -13.8% and the
##     spread +5.2% by 2025 Q1. The post's account holds: spreads in the
##     crisis and after, Bank Rate (more than all of it) since 2021.
##   Beyond the post's data, 2026 Q2 since 2021 Q3: -8.5 = income 6.6 + supply
##     -1.1 + mortgage rate -8.5 + residual -5.4. The income offset is all the
##     wage share (+6.6; per head -0.1), which jumps from 2025 Q2. Re-estimated
##     to 2026 Q2: mortgage rate -10.8, residual -2.9.
##   The wage share on wages alone: employers' social contributions rose 5.6%
##     and 4.5% in 2025 Q2 and Q3 (wages 0.8% and 0.7%), from 18.0% to 19.3%
##     of compensation, with employers' National Insurance; they count in
##     compensation of employees but are no income to households. Without
##     them the model fits a little better (adj. R² 0.546 against 0.534, AIC
##     -737.3 against -733.8, adjustment t -3.62) and its income bars match
##     the post's more closely (0.95). Long run: income 2.2, wage share 2.9,
##     rate -4.4% a point; -4.0% after three years. In 2026 Q2 the wage
##     share's offset is +5.9 rather than +6.6: National Insurance explains
##     little of it. Most of the rise is wages growing while gross
##     disposable income stalled (0.6% and -0.3% in 2025 Q2 and Q3). Its
##     larger rate effect puts the mortgage-rate drag at -11.0 and the
##     residual at -1.7.
##   Credit, 1994-2023: mortgage approvals per dwelling enter with a long-run
##     elasticity of 0.22 (s.e. 0.09, t 3.7); adj. R² 0.515 to 0.564, AIC -668
##     to -680. The residual's share of the variance of annual growth falls
##     from 51% to 32%. Period means, without | with credit (pp):
##       2008-09     residual -8.9 | -3.7, credit -6.8
##       1995-2007   residual 1.2 | 0.5, supply -0.9 | -0.1, credit 0.3
##       2020-21     residual 2.1 | 0.8, supply -1.4 | -0.1
##       2022-25 Q1  mortgage rate -3.5 | -2.7, credit -1.2
##     Supply's effect goes (elasticity -2.5 to -0.2); the rate effect after
##     three years is -4.8% without and -3.9% with credit on this sample.
##     Approvals lead prices (Granger F 3.4, p 0.012), prices do not lead
##     approvals (p 0.45). They fell 32% in 2007 Q4 and 40% in 2008 Q2, while
##     the new-mortgage rate held near 6% and Bank Rate was cut; real prices
##     fell from 2008 Q1. Approvals are where the supply and demand of
##     mortgages meet, so the test shows the quantity of credit matters, not
##     which side moved it. Approvals are dated before completion and the UK
##     HPI at completion, so the Granger tests overstate any lead of credit
##     over prices; and national totals cannot show whether lending follows
##     each price segment's growth, as the travelling wave paper proposes.
##   The flow of lending, 1998-2023 (without credit: adj. R² 0.579, residual
##     55% of the variance, 2008-09 residual -7.9):
##       value of lending       0.658, t 4.8; residual 29%; 2008-09 credit
##                              -7.1, residual -2.0; 1999-2007 income 4.1 to
##                              0.0, credit 4.2
##       number of approvals    0.637, t 4.0; residual 37%; 2008-09 -7.4, -2.1
##       loan-to-value          0.592, t 2.0; residual 54%; 2008-09 -0.5, -7.5
##       number + loan-to-value 0.665, t 4.6 and 3.0; residual 40%; 2008-09
##                              -7.5, -1.1
##     The value carries the price itself (number x loan-to-value x price),
##     so its fit is partly circular. Of its other parts, the number carries
##     the crash: approvals fell by three-quarters from 2007 to 2008 Q4 while
##     the average new loan stayed at 77-89% of the average price, so lenders
##     rationed by refusing loans, not by shrinking them (that average is over
##     the loans granted, so it hides those refused). Value and loan-to-value
##     lead prices (Granger p 0.004 and 0.001); prices lead neither (0.73,
##     0.14). The rate effect after three years shrinks as credit enters:
##     -5.9% without, -4.4% with the number, -2.4% with the value, -0.5% with
##     number and loan-to-value. Higher rates work largely through the credit
##     granted.
##   The travelling wave paper's measure: real £/m² incl. stamp duty rose 2.3%
##     from 2021 Q3 to 2025 Q1 while the UK HPI fell 6.5%; with its larger
##     rate effect the model expects -20.7% from mortgage rates and leaves a
##     residual of +19.5%. Its Chart 1 bars correlate with the post's: income
##     0.85, supply 0.44, mortgage rate 0.89, residual 0.71.
##   The price deciles: the drivers' part explains 8% of the variance of
##     relative growth (each decile's growth less the mean of the ten; R²
##     0.08, its variance 15% of the actual's); top less bottom: sd 8.8 pp,
##     the drivers' part 2.1. Adjustment is faster at the top (-0.05 a
##     quarter in decile 1, -0.19 in decile 9) and the income elasticity
##     higher (0.5-0.8 in deciles 1-4, about 2 in 8-10); the rate effect
##     after three years is alike (-6.2% to -7.8%). The keys move the
##     distribution together; the wave through it is in the residuals.

library(tidyverse)
library(slider) # create_monthly_median() of Main analysis.R smooths with it

options(scipen = 100, width = 200, pillar.sigfig = 7, lifecycle_verbosity = "warning")

setwd("/Users/chrisbeech/Documents/UK housing analysis")

## ---- Settings ----

data_dir <- "Bank of England replication/The keys to house price growth/Data"
chart_dir <- "Bank of England replication/The keys to house price growth/Post charts"
hpi_path <- "Data/UK-HPI-full-file-2026-09.csv"
psqm_path <- "Data/pp-stampduty-psqm.csv"
## Mortgage approvals for house purchase, number a month, from April 1993
## (the Bank's LPMVTVU, as in Credit vs median prices.R): the credit test.
## The Bank's database files, as it gives them: three title lines, then DATE
## and a column named by the code
approvals_path <- "Data/BoE credit/LPMVTVU.csv"
## The flow of lending: the value of those approvals, £m a month, from
## October 1997 (LPMB3C2), and Help to Buy equity loans, £ a month, as that
## script adds them
lending_path <- "Data/BoE credit/LPMB3C2.csv"
help_to_buy_path <- "Data/Help to Buy.csv"
out_dir <- "Bank of England replication/The keys to house price growth/Figures"

post_sample <- as_date(c("1991-01-01", "2023-10-01")) # the post's estimation sample, 1991-2023
decomposition_start <- as_date("1990-10-01") # contributions are changes since the quarter before the sample
post_chart1_start <- as_date("1995-01-01") # its Chart 1: 1995 Q1 to 2025 Q1, 121 quarters
post_last <- as_date("2025-01-01") # the last quarter of both its charts
chart2_base <- as_date("2021-07-01") # Chart 2: change since 2021 Q3
paper_sample_start <- as_date("1995-07-01") # the price per m² data start in January 1995
regime_1997 <- as_date("1997-04-01") # Bank of England independence, May 1997: the check's step

## The post's text
post_text <- list(
  rate_effect = -2.5, # % on house prices of a 100 bp rise in Bank Rate,
  rate_quarter = 12, # fully realised after three years
  tightening = "nearly 10% lower" # real house prices, against unchanged mortgage rates
)

## Chart colours: not the post's. The categorical palette of the pandemic
## replication (blue, orange, aqua, yellow), in the order that passes the
## colour-vision checks for neighbouring segments, so the stack runs in this
## order; white gaps between segments; lines in near-black
component_labels <- c(
  income = "Real income",
  mortgage = "Mortgage rate",
  supply = "Supply",
  credit = "Credit: mortgage approvals",
  residual = "Residual"
)
## The credit test's violet sits between supply and the residual, an order
## that also passes the checks
component_colours <- c(
  "Real income" = "#2a78d6",
  "Mortgage rate" = "#eb6834",
  "Supply" = "#1baf7a",
  "Credit: mortgage approvals" = "#6250d6",
  "Residual" = "#eda100"
)
line_colour <- "#0b0b0b"
## The mortgage rate's two parts: two steps of its orange
split_colours <- c("Bank Rate" = "#c4501f", "Spread of the new-mortgage rate over Bank Rate" = "#f19a72")
pct <- scales::label_number(accuracy = 0.1, style_negative = "minus")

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

## ---- Data: the macro series ----

read_ons <- function(cdid) {
  read_csv(file.path(data_dir, str_glue("ONS {cdid}.csv")), col_names = c("period", "value"), col_types = "cc") |>
    filter(str_detect(period, "^[0-9]{4} Q[1-4]$")) |>
    mutate(quarter = yq(period), value = as.numeric(value), .keep = "none")
}

## The Bank's database files: monthly, quarterly means of complete quarters
read_boe <- function(code) {
  read_csv(file.path(data_dir, str_glue("BoE {code}.csv")), skip = 3, col_types = "cd") |>
    mutate(quarter = floor_date(dmy(DATE), "quarter")) |>
    summarise(value = mean(.data[[code]]), months = n(), .by = quarter) |>
    filter(months == 3) |>
    select(quarter, value)
}

## UK dwelling stock, thousands: Live Table 101 to 2001 (31 December to
## 1990, 31 March from 1991), the ONS's 2024 tables from 2002 (31 March; equal
## to Table 101 in 2002)
read_dwellings <- function() {
  number <- \(x) as.numeric(if_else(str_detect(x, "^[0-9]+(\\.[0-9]+)?$"), x, NA))
  lt101 <- readxl::read_excel(file.path(data_dir, "MHCLG Discontinued_LT_101.xls"), col_names = FALSE, .name_repair = "minimal")
  lt101 <- tibble(label = as.character(lt101[[1]]), stock = number(as.character(lt101[[8]]))) |>
    mutate(basis = case_when(
      str_detect(label, "December") ~ "December",
      str_detect(label, "March") ~ "March",
      str_detect(label, "April") ~ "April"
    )) |>
    fill(basis) |>
    mutate(year = as.integer(str_extract(label, "^[0-9]{4}"))) |>
    filter(!is.na(year), !is.na(stock), year >= 1980, year < 2002, basis != "April") |>
    mutate(date = if_else(basis == "December", make_date(year, 12, 31), make_date(year, 3, 31)))
  ons <- readxl::read_excel(file.path(data_dir, "ONS UK dwelling stock 2024.xlsx"), sheet = "1_UK", skip = 5, col_types = "text") |>
    select(year = Year, stock = `All Dwellings`) |>
    mutate(
      year = coalesce(
        as.integer(str_extract(year, "(?<=March )[0-9]{4}$")),
        ## two rows hold Excel serial dates
        year(as_date(as.integer(str_extract(year, "^[0-9]{5}$")), origin = "1899-12-30"))
      ),
      stock = number(stock) / 1000,
      date = make_date(year, 3, 31)
    ) |>
    filter(!is.na(stock))
  bind_rows(lt101 |> select(date, stock), ons |> select(date, stock)) |>
    arrange(date)
}
dwellings <- read_dwellings()

macro <- list(
  read_ons("NRJR") |> rename(rhdi = value), # real household disposable income, £m 2024 prices
  read_ons("RPHQ") |> rename(gdi = value), # gross disposable income, £m
  read_ons("ROYI") |> rename(coe = value), # compensation of employees received, £m
  read_ons("ROYJ") |> rename(wages = value), # of which wages and salaries (D.11), £m: the check
  read_ons("YBFS") |> rename(deflator = value), # consumption deflator, 2024 = 100
  read_ons("EBAQ") |> rename(population = value), # thousands
  read_boe("IUMABEDR") |> rename(bank = value), # Bank Rate
  read_boe("CFMBJ95") |> rename(new_lending = value), # effective rate on new mortgages, from 2004
  read_boe("IUMTLMV") |> rename(svr_boe = value), # standard variable (revert-to) rate, from 1995
  read_csv(file.path(data_dir, "FRED HVMRUKQ.csv"), col_types = "Dd") |>
    rename(quarter = observation_date, svr_history = HVMRUKQ) # the Bank's variable rate history, to 2016
) |>
  reduce(\(a, b) full_join(a, b, join_by(quarter))) |>
  arrange(quarter) |>
  filter(quarter >= "1975-01-01", quarter <= max(quarter[!is.na(rhdi)]))

## The new-mortgage rate. The historical series equals IUMTLMV in 1995-96 and
## is used only before 1995.
macro <- macro |> mutate(svr = coalesce(svr_boe, svr_history))
svr_gap <- macro |>
  filter(year(quarter) == 2004) |>
  summarise(gap = mean(svr - new_lending)) |>
  pull(gap)
macro <- macro |> mutate(mortgage = coalesce(new_lending, svr - svr_gap))

## Dwellings at mid-quarter: log-linear between the observations (approx(),
## base R linear interpolation), and beyond the last at its 2019-24 growth
dwelling_growth <- dwellings |>
  filter(year(date) %in% c(2019, 2024), month(date) == 3) |>
  summarise(g = diff(log(stock)) / 5) |>
  pull(g)
last_dwellings <- slice_tail(dwellings, n = 1)
macro <- macro |>
  mutate(
    mid = quarter + days(45),
    log_dwellings = approx(as.numeric(dwellings$date), log(dwellings$stock), as.numeric(mid))$y,
    log_dwellings = if_else(
      mid > last_dwellings$date,
      log(last_dwellings$stock) + dwelling_growth * as.numeric(mid - last_dwellings$date) / 365.25,
      log_dwellings
    )
  ) |>
  select(-mid)

## The model's drivers
macro_vars <- macro |>
  mutate(
    y = log(rhdi / population), # log real income per head
    y_total = log(rhdi), # the check: real income in total
    w = log(coe / gdi), # log wage share of income
    ## the check: wages and salaries alone, without employers' social
    ## contributions (D.12), which jump with National Insurance in April 2025
    w_wages = log(wages / gdi),
    r = mortgage,
    h = log_dwellings - log(population / 1000), # log dwellings per head
    log_deflator = log(deflator / 100)
  ) |>
  select(quarter, y, y_total, w, w_wages, r, h, bank, svr, log_deflator)
tick("Macro data")

## ---- Data: house prices ----

## Seasonal adjustment by STL (loess decomposition; base R stats, no tidyverse
## equivalent): the log series less its seasonal component, the pattern free
## to drift slowly (s.window = 7)
stl_sa <- function(quarter, x) {
  fit <- stl(ts(x, start = c(year(min(quarter)), quarter(min(quarter))), frequency = 4), s.window = 7, robust = TRUE)
  x - as.numeric(fit$time.series[, "seasonal"])
}

## UK HPI, United Kingdom (the post's measure) and England and Wales (a check)
hpi <- read_csv(hpi_path, col_select = c(Date, RegionName, AveragePrice, AveragePriceSA), show_col_types = FALSE) |>
  filter(RegionName %in% c("United Kingdom", "England and Wales")) |>
  mutate(quarter = floor_date(dmy(Date), "quarter")) |>
  summarise(
    lp = mean(log(AveragePrice)),
    lp_ons_sa = mean(log(AveragePriceSA)), # the ONS's own seasonal adjustment, from 2005
    months = n(),
    .by = c(RegionName, quarter)
  ) |>
  filter(months == 3) |>
  arrange(RegionName, quarter) |>
  ## The ONS's own seasonal adjustment where it exists (from 2005 for the UK,
  ## 1995 for England and Wales), chained onto STL before
  mutate(
    lp_stl = stl_sa(quarter, lp),
    splice = min(quarter[!is.na(lp_ons_sa)]),
    lp_sa = if_else(
      quarter < splice,
      lp_stl,
      lp_stl[quarter == splice] + lp_ons_sa - lp_ons_sa[quarter == splice]
    ),
    .by = RegionName
  )

## The travelling wave paper's measure: monthly median £/m² incl. stamp duty,
## all sales and each of its price deciles (each month's sales ranked by
## £/m²). As Main analysis.R, the month of the last Date of Transfer is
## dropped.
psqm <- read_csv(
  psqm_path,
  col_select = c(`Date of Transfer`, `Local Authority`, Region, `Property Type`, Price_inc_Stamp_Duty),
  show_col_types = FALSE
)
last_complete <- floor_date(max(psqm$`Date of Transfer`), "month")
psqm <- psqm |> filter(`Date of Transfer` < last_complete)
psqm_monthly <- bind_rows(
  create_monthly_median(psqm, group_by_var = "quantile", n_quantiles = 1) |> mutate(series = "All sales"),
  create_monthly_median(psqm, group_by_var = "quantile", n_quantiles = 10) |> mutate(series = str_c("Decile ", quantile))
) |>
  select(series, Date, median_price)
psqm_sales <- nrow(psqm)
rm(psqm)
invisible(gc())
psqm_quarterly <- psqm_monthly |>
  mutate(quarter = floor_date(Date, "quarter")) |>
  summarise(lp = mean(log(median_price)), months = n(), .by = c(series, quarter)) |>
  filter(months == 3) |>
  arrange(series, quarter) |>
  mutate(lp_sa = stl_sa(quarter, lp), .by = series)
tick("House prices")

## All price series in one table: p, the log real price, seasonally adjusted
prices <- bind_rows(
  hpi |> mutate(series = if_else(RegionName == "United Kingdom", "UK HPI", "UK HPI, England and Wales")) |> select(series, quarter, lp_sa),
  psqm_quarterly |> mutate(series = if_else(series == "All sales", "£/m²", series)) |> select(series, quarter, lp_sa)
) |>
  inner_join(macro_vars |> select(quarter, log_deflator), join_by(quarter)) |>
  mutate(p = lp_sa - log_deflator) |>
  select(series, quarter, p)

## ---- The post's charts, read off its images ----

## Each pixel is classed by the nearest of the chart's colours; in each
## column, a bar is the run of bar colours outward from the zero line (the
## line drawn over it, in the run, goes to the nearer bar colour), and its
## value comes from the pixel rows, calibrated on the gridlines. A bar's
## value is the median over its middle columns; the line's is the mean row of
## its pixels at the bar's centre. Text in the series colours is masked.
digitize_chart <- function(path, colours, zero_row, px_per_pp, text_boxes) {
  img <- png::readPNG(path)
  px <- expand_grid(y = seq_len(dim(img)[1]), x = 60:840) |>
    mutate(r = 255 * img[cbind(y, x, 1)], g = 255 * img[cbind(y, x, 2)], b = 255 * img[cbind(y, x, 3)])
  ## nearest colour (outer(): the matrix of squared distances, base R)
  d2 <- outer(px$r, colours$r, "-")^2 + outer(px$g, colours$g, "-")^2 + outer(px$b, colours$b, "-")^2
  px <- px |>
    mutate(class = colours$class[max.col(-d2, ties.method = "first")]) |>
    select(x, y, class)
  px <- reduce(text_boxes, \(px, box) {
    px |> mutate(class = if_else(between(x, box[1], box[2]) & between(y, box[3], box[4]), "background", class))
  }, .init = px)
  bar_classes <- c("income", "supply", "mortgage", "residual")
  one_side <- function(side) {
    px |>
      filter(if (side == "up") y < zero_row - 0.5 else y > zero_row + 0.5) |>
      mutate(dist = abs(y - zero_row)) |>
      arrange(x, dist) |>
      group_by(x) |>
      mutate(
        is_bar = class %in% bar_classes,
        started = cumany(is_bar),
        ended = cumany(started & class == "background")
      ) |>
      filter(started, !ended) |>
      filter(dist <= max(dist[is_bar])) |>
      mutate(
        inner = if_else(is_bar, class, NA),
        outer = inner,
        d_inner = if_else(is_bar, dist, NA),
        d_outer = d_inner
      ) |>
      fill(inner, d_inner, .direction = "down") |>
      fill(outer, d_outer, .direction = "up") |>
      mutate(
        class = case_when(is_bar ~ class, dist - d_inner <= d_outer - dist ~ inner, .default = outer),
        from = if_else(row_number() == 1, 0, dist - 0.5)
      ) |>
      group_by(x, class) |>
      summarise(value = sum(dist + 0.5 - from) / px_per_pp * if_else(side == "up", 1, -1), .groups = "drop")
  }
  bars <- bind_rows(one_side("up"), one_side("down")) |>
    summarise(value = sum(value), .by = c(x, class))
  columns <- bars |>
    distinct(x) |>
    arrange(x) |>
    mutate(bar = cumsum(x - lag(x, default = -1L) > 1))
  line <- px |>
    filter(class == "line") |>
    summarise(line = (zero_row - mean(y)) / px_per_pp, .by = x) |>
    arrange(x)
  bars |>
    inner_join(columns, join_by(x)) |>
    complete(nesting(x, bar), class = bar_classes, fill = list(value = 0)) |>
    mutate(centre = mean(range(x)), width = n_distinct(x), .by = bar) |>
    filter(width <= 2 | between(x, min(x) + 1, max(x) - 1), .by = bar) |>
    summarise(value = median(value), .by = c(bar, centre, class)) |>
    pivot_wider(names_from = class, values_from = value) |>
    mutate(line = approx(line$x, line$line, centre, rule = 2)$y) |>
    arrange(bar)
}
chart_colours <- function(income, residual, mortgage, supply) {
  tribble(
    ~class, ~r, ~g, ~b,
    "line", 52, 215, 215,
    "zero", 245, 245, 245,
    "grid", 124, 137, 150,
    "background", 18, 38, 62,
    "background", 0, 20, 46
  ) |>
    bind_rows(tibble(class = c("income", "residual", "mortgage", "supply"), r = c(income[1], residual[1], mortgage[1], supply[1]),
      g = c(income[2], residual[2], mortgage[2], supply[2]), b = c(income[3], residual[3], mortgage[3], supply[3])))
}
## Chart 1: gridlines 25 to -25 at rows 53.5 to 464.5, zero at row 259;
## Chart 2: 10 to -15 at rows 56 to 451, zero at 214.5. Text boxes: x0, x1, y0, y1.
post_chart1 <- digitize_chart(
  file.path(chart_dir, "Chart-1-1.png"),
  chart_colours(c(255, 124, 0), c(255, 84, 217), c(175, 121, 255), c(240, 195, 48)),
  zero_row = 259, px_per_pp = (464.5 - 53.5) / 50,
  text_boxes = list(c(85, 200, 100, 130), c(325, 435, 135, 165), c(565, 740, 140, 168), c(110, 178, 300, 333), c(645, 775, 305, 335))
)
post_chart2 <- digitize_chart(
  file.path(chart_dir, "Chart-2-1.png"),
  chart_colours(c(255, 114, 0), c(255, 80, 201), c(159, 112, 255), c(213, 175, 54)),
  zero_row = 214.5, px_per_pp = (451 - 56) / 25,
  text_boxes = list(c(112, 310, 85, 115), c(430, 550, 85, 116), c(95, 165, 238, 268), c(175, 306, 298, 328), c(540, 625, 392, 422))
)
if (nrow(post_chart1) != 121 || nrow(post_chart2) != 14) {
  rlang::abort(str_glue("Expected 121 and 14 bars, read {nrow(post_chart1)} and {nrow(post_chart2)}"))
}
post_chart1 <- post_chart1 |> mutate(quarter = seq(post_chart1_start, by = "quarter", length.out = n()))
post_chart2 <- post_chart2 |> mutate(quarter = seq(chart2_base %m+% months(3), by = "quarter", length.out = n()))
tick("The post's charts")

## ---- The model ----

levels_vars <- c("y", "w", "r", "h")

## The estimation frame: the price series with the drivers, their lags and
## changes. income = "y_total" for the check with real income in total,
## wage = "w_wages" for the wage share on wages and salaries alone.
ecm_frame <- function(series_name, income = "y", rate = "r", wage = "w") {
  macro_vars |>
    mutate(y = .data[[income]], r = .data[[rate]], w = .data[[wage]]) |>
    inner_join(prices |> filter(series == series_name) |> select(quarter, p), join_by(quarter)) |>
    arrange(quarter) |>
    mutate(
      dp = p - lag(p),
      across(c(p, all_of(levels_vars)), lag, .names = "L_{.col}"),
      D_y = y - lag(y),
      D_r = r - lag(r),
      L_dp = lag(dp),
      step_1997 = as.numeric(quarter >= regime_1997)
    )
}

## OLS (lm(), base R) of the error-correction model
fit_ecm <- function(frame, from, to, lagged_growth = TRUE, step = FALSE) {
  rhs <- c("L_p", str_c("L_", levels_vars), "D_y", "D_r", if (lagged_growth) "L_dp", if (step) "step_1997")
  lm(reformulate(rhs, "dp"), data = frame |> filter(between(quarter, from, to)))
}

## Long-run coefficients -b/a, with delta-method standard errors (the
## gradient of -b/a in (b, a) through the coefficients' covariance matrix)
long_run <- function(fit, vars = levels_vars) {
  b <- coef(fit)
  v <- vcov(fit)
  a <- b[["L_p"]]
  map(set_names(vars), \(x) {
    term <- str_c("L_", x)
    g <- c(-1 / a, b[[term]] / a^2)
    idx <- c(term, "L_p")
    tibble(estimate = -b[[term]] / a, se = sqrt(drop(t(g) %*% v[idx, idx] %*% g)))
  }) |>
    list_rbind(names_to = "driver")
}

## The model in levels: p_t = a1 p_(t-1) + a2 p_(t-2) + sum over drivers of
## b0 x_t + b1 x_(t-1). From the error-correction form: a1 = 1 + a + f,
## a2 = -f, b0 = g, b1 = b - g. vars adds "a" for the credit test.
lag_polynomials <- function(b, vars = levels_vars) {
  get <- \(n) if (n %in% names(b)) b[[n]] else 0
  list(
    ar = c(1 + get("L_p") + get("L_dp"), -get("L_dp")),
    x = map(set_names(vars), \(x) c(get(str_c("D_", x)), get(str_c("L_", x)) - get(str_c("D_", x))))
  )
}

## A driver's contribution to the log price: its change since the first
## quarter through the lag polynomials, C_t = a1 C_(t-1) + a2 C_(t-2) +
## b0 x~_t + b1 x~_(t-1) (stats::filter(method = "recursive") is that
## recursion, base R)
propagate <- function(x, ar, bx) {
  dx <- x - x[1]
  u <- bx[1] * dx + bx[2] * lag(dx, default = 0)
  as.numeric(stats::filter(u, ar, method = "recursive"))
}

## The response of real house prices (%) to a permanent 1 pp rise in the
## mortgage rate, in each quarter from the rise (quarter 1)
rate_response <- function(b, quarters = 24) {
  lp <- lag_polynomials(b)
  tibble(quarter = 1:quarters, response = 100 * propagate(c(0, rep(1, quarters)), lp$ar, lp$x$r)[-1])
}

## The response with a 90% band from 2,000 draws of the coefficients
## (normal, with their covariance; chol(), base R)
rate_response_band <- function(fit, quarters = 24, draws = 2000) {
  b <- coef(fit)
  chol_v <- t(chol(vcov(fit)))
  set.seed(20251113)
  map(seq_len(draws), \(i) rate_response(set_names(b + drop(chol_v %*% rnorm(length(b))), names(b)), quarters)) |>
    list_rbind() |>
    summarise(lo = quantile(response, 0.05), hi = quantile(response, 0.95), .by = quarter) |>
    inner_join(rate_response(b, quarters), join_by(quarter))
}

## Contributions to the log real price since the quarter before the sample
## (t0): real income (with the wage share), supply, the mortgage rate (and
## its split into Bank Rate and the spread over it), credit when the model
## has it (the sum of its credit terms: a the number of approvals, v the value
## of lending, l the loan-to-value; zero otherwise) and the residual
contributions <- function(fit, frame, t0, lp = lag_polynomials(coef(fit))) {
  frame <- frame |> filter(quarter >= t0, !is.na(y), !is.na(p))
  credit_terms <- intersect(names(lp$x), c("a", "v", "l"))
  credit_total <- map(credit_terms, \(x) propagate(frame[[x]], lp$ar, lp$x[[x]])) |>
    reduce(`+`, .init = rep(0, nrow(frame)))
  frame |>
    mutate(
      income_per_head = propagate(y, lp$ar, lp$x$y),
      wage_share = propagate(w, lp$ar, lp$x$w),
      income = income_per_head + wage_share,
      supply = propagate(h, lp$ar, lp$x$h),
      mortgage = propagate(r, lp$ar, lp$x$r),
      bank_rate = propagate(bank, lp$ar, lp$x$r),
      spread = propagate(r - bank, lp$ar, lp$x$r),
      credit = credit_total,
      actual = p - first(p),
      residual = actual - income - supply - mortgage - credit
    ) |>
    select(quarter, actual, income, income_per_head, wage_share, supply, mortgage, bank_rate, spread, credit, residual)
}
contribution_cols <- c("actual", "income", "income_per_head", "wage_share", "supply", "mortgage", "bank_rate", "spread", "credit", "residual")
## Chart 1: changes on a year earlier; Chart 2: changes since its base, in %
annual <- function(contrib) {
  contrib |>
    mutate(across(all_of(contribution_cols), \(v) 100 * (v - lag(v, 4)))) |>
    filter(!is.na(actual))
}
since <- function(contrib, base = chart2_base) {
  contrib |>
    mutate(across(all_of(contribution_cols), \(v) 100 * (v - v[quarter == base]))) |>
    filter(quarter > base)
}

## ---- Estimation ----

frame_uk <- ecm_frame("UK HPI")
fit_main <- fit_ecm(frame_uk, post_sample[1], post_sample[2])
last_quarter <- max(frame_uk$quarter[!is.na(frame_uk$dp) & !is.na(frame_uk$y)])
frame_psqm <- ecm_frame("£/m²")
fit_psqm <- fit_ecm(frame_psqm, paper_sample_start, post_sample[2])

contrib_main <- contributions(fit_main, frame_uk, decomposition_start)
contrib_psqm <- contributions(fit_psqm, frame_psqm, paper_sample_start %m-% months(3))

## The model the post's bars imply on these data: the lag polynomials that
## best turn this script's drivers into its income, supply and mortgage-rate
## bars, in both charts (least squares by optim(), base R). Parameters: a1,
## a2; b0 and b1 of income; b1 of the wage share; b1 of supply; b0 and b1 of
## the mortgage rate. Started from this script's estimates and from the
## values of a first search; the better fit is kept.
fit_post_bars <- function(frame, start_from) {
  fr <- frame |> filter(quarter >= decomposition_start, !is.na(y))
  i1 <- match(post_chart1$quarter, fr$quarter)
  i2 <- match(post_chart2$quarter, fr$quarter)
  ib <- match(chart2_base, fr$quarter)
  bars_of <- function(par) {
    list(
      income = 100 * (propagate(fr$y, par[1:2], par[3:4]) + propagate(fr$w, par[1:2], c(0, par[5]))),
      supply = 100 * propagate(fr$h, par[1:2], c(0, par[6])),
      mortgage = 100 * propagate(fr$r, par[1:2], par[7:8])
    )
  }
  loss <- function(par) {
    b <- bars_of(par)
    sum(map_dbl(names(b), \(k) {
      sum((b[[k]][i1] - b[[k]][i1 - 4] - post_chart1[[k]])^2) + sum((b[[k]][i2] - b[[k]][ib] - post_chart2[[k]])^2)
    }))
  }
  lp <- lag_polynomials(coef(start_from))
  starts <- list(
    c(lp$ar, lp$x$y, sum(lp$x$w), sum(lp$x$h), lp$x$r),
    c(1.62, -0.72, 0.27, -0.17, 0.13, -0.05, -0.0047, 0.0020)
  )
  best <- map(starts, \(s) {
    o <- optim(s, loss, method = "Nelder-Mead", control = list(maxit = 50000, reltol = 1e-14))
    reduce(1:4, \(o, i) optim(o$par, loss, method = "BFGS", control = list(maxit = 5000, reltol = 1e-14)), .init = o)
  }) |>
    (\(fits) fits[[which.min(map_dbl(fits, "value"))]])()
  par <- best$par
  ## back to the error-correction form
  a <- par[1] + par[2] - 1
  coefs <- c(L_p = a, L_dp = -par[2], D_y = par[3], L_y = par[3] + par[4], L_w = par[5], L_h = par[6], D_r = par[7], L_r = par[7] + par[8])
  b <- bars_of(par)
  fit_quality <- map(set_names(names(b)), \(k) {
    tibble(
      cor_chart1 = cor(b[[k]][i1] - b[[k]][i1 - 4], post_chart1[[k]]),
      rmse_chart1 = sqrt(mean((b[[k]][i1] - b[[k]][i1 - 4] - post_chart1[[k]])^2)),
      rmse_chart2 = sqrt(mean((b[[k]][i2] - b[[k]][ib] - post_chart2[[k]])^2))
    )
  }) |>
    list_rbind(names_to = "bar")
  list(coefs = coefs, fit_quality = fit_quality)
}
post_implied <- fit_post_bars(frame_uk, fit_main)
post_implied_total <- fit_post_bars(ecm_frame("UK HPI", income = "y_total"), fit_main)
tick("Models")

## ---- Checks ----

cli::cat_line("\n==== Checks ====")
cli::cat_line(str_glue(
  "Macro data {format(min(macro$quarter))} to {format(max(macro$quarter))}; the model's frame to {format(last_quarter)}. ",
  "Standard variable rate less the new-lending rate in 2004: {round(svr_gap, 2)} pp."
))
cli::cat_line(str_glue("Price per m²: {psqm_sales} sales to {format(last_complete %m-% months(1), '%B %Y')}."))
hpi |>
  filter(RegionName == "United Kingdom", !is.na(lp_ons_sa)) |>
  summarise(
    `STL vs ONS seasonal adjustment, quarterly growth from 2005: correlation` = cor(diff(lp_stl), diff(lp_ons_sa)),
    `sd of the difference (pp)` = 100 * sd(diff(lp_stl) - diff(lp_ons_sa))
  ) |>
  print()
line_check <- annual(contrib_main) |>
  inner_join(post_chart1 |> select(quarter, post = line), join_by(quarter))
line_check |>
  summarise(
    `Real UK HPI growth vs the post's Chart 1 line: correlation` = cor(actual, post),
    `RMSE (pp)` = sqrt(mean((actual - post)^2))
  ) |>
  print()
bind_rows(
  post_chart1 |> mutate(chart = "Chart 1"),
  post_chart2 |> mutate(chart = "Chart 2")
) |>
  mutate(gap = line - (income + supply + mortgage + residual)) |>
  summarise(
    bars = n(),
    `mean |bars - line| (pp)` = mean(abs(gap)),
    `max |bars - line| (pp)` = max(abs(gap)),
    .by = chart
  ) |>
  print()
contrib_main |>
  summarise(
    `max |components - actual|` = max(abs(income + supply + mortgage + residual - actual)),
    `max |Bank Rate + spread - mortgage|` = max(abs(bank_rate + spread - mortgage))
  ) |>
  print()
## Diagnostics of the main model: Breusch-Godfrey (4 lags) and the bounds
## test of Pesaran, Shin and Smith (2001): F on the lagged levels, t on the
## lagged price; case III, k = 4, asymptotic 5% bounds F 2.86-4.01, t -2.86 to -3.99
bounds_f <- anova(
  lm(reformulate(c("D_y", "D_r", "L_dp"), "dp"), data = fit_main$model),
  fit_main
)$F[2]
tibble(
  `adj. R²` = summary(fit_main)$adj.r.squared,
  `s.e. (%)` = 100 * sigma(fit_main),
  `Breusch-Godfrey(4) p` = lmtest::bgtest(fit_main, order = 4)$p.value,
  `bounds F` = bounds_f,
  `bounds t` = coef(summary(fit_main))["L_p", "t value"]
) |>
  print()

## ---- The coefficients, and those the post's bars imply ----

cli::cat_line("\n==== The model, 1991 Q1-2023 Q4, UK HPI ====")
coef_table <- function(fit) {
  coef(summary(fit)) |>
    as_tibble(rownames = "term") |>
    select(term, estimate = Estimate, se = `Std. Error`, t = `t value`)
}
print(coef_table(fit_main))
implied_long_run <- function(coefs) {
  map(set_names(levels_vars), \(x) tibble(estimate = -coefs[[str_c("L_", x)]] / coefs[["L_p"]])) |>
    list_rbind(names_to = "driver")
}
model_comparison <- long_run(fit_main) |>
  select(driver, replication = estimate, se) |>
  inner_join(implied_long_run(post_implied$coefs) |> rename(post_bars = estimate), join_by(driver)) |>
  inner_join(implied_long_run(post_implied_total$coefs) |> rename(post_bars_total_income = estimate), join_by(driver)) |>
  mutate(driver = recode_values(driver,
    "y" ~ "Real income (elasticity)",
    "w" ~ "Wage share (elasticity)",
    "r" ~ "Mortgage rate (per pp)",
    "h" ~ "Dwellings per head (elasticity)"
  )) |>
  bind_rows(
    tibble(
      driver = c("Adjustment a", "Lagged growth f", "Short run: income growth g_y", "Short run: change in rate g_r"),
      replication = coef(fit_main)[c("L_p", "L_dp", "D_y", "D_r")],
      se = coef(summary(fit_main))[c("L_p", "L_dp", "D_y", "D_r"), "Std. Error"],
      post_bars = post_implied$coefs[c("L_p", "L_dp", "D_y", "D_r")],
      post_bars_total_income = post_implied_total$coefs[c("L_p", "L_dp", "D_y", "D_r")]
    )
  )
print(model_comparison)
cli::cat_line("How well the implied model reproduces the post's bars (per-head income | total income):")
print(post_implied$fit_quality)
print(post_implied_total$fit_quality)

## ---- The rate effect ----

cli::cat_line("\n==== A permanent 100 bp rise in the mortgage rate: real house prices (%) ====")
frame_ew <- ecm_frame("UK HPI, England and Wales")
rate_variants <- list(
  "Replication: UK HPI, 1991-2023" = fit_main,
  "+ 1997 step" = fit_ecm(frame_uk, post_sample[1], post_sample[2], step = TRUE),
  "Without lagged growth (the post's text)" = fit_ecm(frame_uk, post_sample[1], post_sample[2], lagged_growth = FALSE),
  "Real income in total" = fit_ecm(ecm_frame("UK HPI", income = "y_total"), post_sample[1], post_sample[2]),
  "Standard variable rate throughout" = fit_ecm(ecm_frame("UK HPI", rate = "svr"), post_sample[1], post_sample[2]),
  "Wage share on wages and salaries" = fit_ecm(ecm_frame("UK HPI", wage = "w_wages"), post_sample[1], post_sample[2]),
  "UK HPI, 1991-2019" = fit_ecm(frame_uk, post_sample[1], as_date("2019-10-01")),
  "UK HPI, to 2026 Q2" = fit_ecm(frame_uk, post_sample[1], last_quarter),
  "UK HPI, from 1995 Q3" = fit_ecm(frame_uk, paper_sample_start, post_sample[2]),
  "UK HPI, England and Wales, from 1995 Q3" = fit_ecm(frame_ew, paper_sample_start, post_sample[2]),
  "Travelling wave paper's measure, £/m², from 1995 Q3" = fit_psqm,
  "Travelling wave paper's measure, £/m², 1995 Q3-2026 Q2" = fit_ecm(frame_psqm, paper_sample_start, last_quarter)
)
rate_table <- imap(rate_variants, \(fit, name) {
  resp <- rate_response(coef(fit), 40)
  lr <- long_run(fit) |> filter(driver == "r")
  tibble(
    model = name,
    a = coef(fit)[["L_p"]],
    t_a = coef(summary(fit))["L_p", "t value"],
    `after 1 year` = resp$response[4],
    `after 2 years` = resp$response[8],
    `after 3 years` = resp$response[12],
    `long run` = 100 * lr$estimate,
    `long run s.e.` = 100 * lr$se
  )
}) |>
  list_rbind() |>
  bind_rows(
    rate_response(post_implied$coefs, 40) |>
      summarise(
        model = "Implied by the post's bars",
        `after 1 year` = response[4], `after 2 years` = response[8], `after 3 years` = response[12],
        `long run` = 100 * -post_implied$coefs[["L_r"]] / post_implied$coefs[["L_p"]]
      ),
    tibble(model = "The post's text", `after 3 years` = post_text$rate_effect)
  )
print(rate_table)
rate_variant_fits <- rate_variants
## The replication's 90% band, and the 1997 step of the check
band_main <- rate_response_band(fit_main, 24)
band_main |>
  filter(quarter %in% c(4, 8, 12, 24)) |>
  print()
coef(summary(rate_variants[["+ 1997 step"]]))["step_1997", , drop = FALSE] |>
  as_tibble(rownames = "term") |>
  print()

## ---- The wage share on wages alone ----

## Compensation of employees includes employers' social contributions (D.12),
## which rose with employers' National Insurance in April 2025 but are no
## income to households. The check: the wage share on wages and salaries
## (D.11) alone, the same model and sample.
cli::cat_line("\n==== The wage share: compensation of employees (main) or wages and salaries alone (check) ====")
macro |>
  mutate(
    employer_contributions = coe - wages,
    `employers' contributions, % of compensation` = 100 * employer_contributions / coe,
    `employers' contributions, growth (%)` = 100 * (log(employer_contributions) - log(lag(employer_contributions))),
    `wages, growth (%)` = 100 * (log(wages) - log(lag(wages))),
    `gross disposable income, growth (%)` = 100 * (log(gdi) - log(lag(gdi)))
  ) |>
  filter(between(quarter, as_date("2024-10-01"), last_quarter)) |>
  select(quarter, starts_with("employers'"), `wages, growth (%)`, `gross disposable income, growth (%)`) |>
  print()
frame_wages <- ecm_frame("UK HPI", wage = "w_wages")
fit_wages <- rate_variants[["Wage share on wages and salaries"]]
contrib_wages <- contributions(fit_wages, frame_wages, decomposition_start)
wage_check <- bind_rows(
  long_run(fit_main) |> mutate(model = "Compensation of employees (main)"),
  long_run(fit_wages) |> mutate(model = "Wages and salaries")
) |>
  select(model, driver, estimate, se) |>
  pivot_wider(names_from = driver, values_from = c(estimate, se))
print(wage_check)
bind_rows(
  since(contrib_main) |> mutate(model = "Compensation of employees (main)"),
  since(contrib_wages) |> mutate(model = "Wages and salaries")
) |>
  filter(quarter %in% as_date(c("2025-01-01", "2026-04-01"))) |>
  select(quarter, model, actual, income, income_per_head, wage_share, supply, mortgage, residual) |>
  arrange(quarter, model) |>
  print()
annual(contrib_wages) |>
  inner_join(post_chart1 |> select(quarter, p_income = income, p_supply = supply, p_mortgage = mortgage, p_residual = residual), join_by(quarter)) |>
  summarise(
    cor_income = cor(income, p_income),
    cor_supply = cor(supply, p_supply),
    cor_mortgage = cor(mortgage, p_mortgage),
    cor_residual = cor(residual, p_residual)
  ) |>
  print()
tibble(
  model = c("Compensation of employees (main)", "Wages and salaries"),
  `adj. R²` = c(summary(fit_main)$adj.r.squared, summary(fit_wages)$adj.r.squared),
  AIC = c(AIC(fit_main), AIC(fit_wages))
) |>
  print()

## ---- Chart 1: annual real house price growth ----

cli::cat_line("\n==== Chart 1: contributions to annual real house price growth (pp), period means ====")
periods <- tribble(
  ~period, ~from, ~to,
  "1995-2007", "1995-01-01", "2007-10-01",
  "2008-09", "2008-01-01", "2009-10-01",
  "2010-19", "2010-01-01", "2019-10-01",
  "2020-21", "2020-01-01", "2021-10-01",
  "2022-25 Q1", "2022-01-01", "2025-01-01",
  "1995-2025 Q1", "1995-01-01", "2025-01-01",
  "Beyond: 2025 Q2-2026 Q2", "2025-04-01", "2026-04-01"
) |>
  mutate(across(c(from, to), as_date))
chart1_long <- bind_rows(
  post_chart1 |> select(quarter, actual = line, income, supply, mortgage, residual) |> mutate(source = "Post"),
  annual(contrib_main) |> mutate(source = "Replication"),
  annual(contrib_psqm) |> mutate(source = "£/m²")
)
chart1_periods <- periods |>
  cross_join(chart1_long) |>
  filter(between(quarter, from, to)) |>
  summarise(across(c(actual, income, supply, mortgage, residual), mean), quarters = n(), .by = c(period, source)) |>
  arrange(fct(period, levels = periods$period), fct(source, levels = c("Post", "Replication", "£/m²")))
print(chart1_periods, n = Inf)
chart1_long |>
  filter(source != "Post") |>
  inner_join(post_chart1 |> select(quarter, p_income = income, p_supply = supply, p_mortgage = mortgage, p_residual = residual), join_by(quarter)) |>
  summarise(
    cor_income = cor(income, p_income),
    cor_supply = cor(supply, p_supply),
    cor_mortgage = cor(mortgage, p_mortgage),
    cor_residual = cor(residual, p_residual),
    quarters = n(),
    .by = source
  ) |>
  print()

## ---- Chart 2: since 2021 Q3 ----

cli::cat_line("\n==== Chart 2: change since 2021 Q3 (%) ====")
fit_main_2026 <- rate_variants[["UK HPI, to 2026 Q2"]]
chart2_long <- bind_rows(
  post_chart2 |> select(quarter, actual = line, income, supply, mortgage, residual) |> mutate(source = "Post"),
  since(contrib_main) |> mutate(source = "Replication"),
  since(contributions(fit_main_2026, frame_uk, decomposition_start)) |> mutate(source = "Replication, estimated to 2026 Q2"),
  since(contrib_psqm) |> mutate(source = "£/m²")
)
chart2_long |>
  filter(quarter %in% as_date(c("2022-04-01", "2022-10-01", "2023-10-01", "2025-01-01", "2026-04-01"))) |>
  select(quarter, source, actual, income, income_per_head, wage_share, supply, mortgage, bank_rate, spread, residual) |>
  arrange(quarter, fct(source, levels = c("Post", "Replication", "Replication, estimated to 2026 Q2", "£/m²"))) |>
  print(n = Inf)
chart2_long |>
  filter(source == "Replication") |>
  summarise(
    `trough of the mortgage-rate contribution` = min(mortgage),
    `in quarter` = format(quarter[which.min(mortgage)]),
    `trough of the residual` = min(residual),
    `residual's quarter` = format(quarter[which.min(residual)])
  ) |>
  print()

## ---- The mortgage rate: Bank Rate and the spread ----

cli::cat_line("\n==== The mortgage rate's contribution split: Bank Rate and the spread over it (pp of annual growth) ====")
annual(contrib_main) |>
  mutate(period = case_when(
    between(quarter, as_date("1995-01-01"), as_date("2007-10-01")) ~ "1995-2007",
    between(quarter, as_date("2008-07-01"), as_date("2009-10-01")) ~ "2008 Q3-2009 Q4 (the crisis)",
    between(quarter, as_date("2010-01-01"), as_date("2012-10-01")) ~ "2010-12",
    between(quarter, as_date("2013-01-01"), as_date("2016-10-01")) ~ "2013-16",
    between(quarter, as_date("2017-01-01"), as_date("2019-10-01")) ~ "2017-19",
    between(quarter, as_date("2023-01-01"), as_date("2025-01-01")) ~ "2023-25 Q1",
    between(quarter, as_date("2025-04-01"), as_date("2026-04-01")) ~ "Beyond: 2025 Q2-2026 Q2"
  )) |>
  filter(!is.na(period)) |>
  summarise(across(c(mortgage, bank_rate, spread), mean), .by = period) |>
  print()
since(contrib_main) |>
  filter(quarter %in% as_date(c("2023-10-01", "2025-01-01", "2026-04-01"))) |>
  select(quarter, mortgage, bank_rate, spread) |>
  print()

## ---- Beyond the post: the quantity of credit ----

## The post's model has no credit term; Auterson (2014) had a credit
## rationing term, which the post drops. The test: mortgage approvals for
## house purchase per dwelling (log, seasonally adjusted by STL), last
## quarter's level in the long run. The series starts in April 1993, so both
## models, with and without it, are fitted on 1994 Q1-2023 Q4 and decomposed
## from 1993 Q4. Approvals are where the supply and demand of mortgages meet,
## so the test cannot tell the two apart; the Granger tests show which way
## approvals and prices lead.
cli::cat_line("\n==== Credit: mortgage approvals in the model, 1994 Q1-2023 Q4 ====")
credit_start <- as_date("1994-01-01")
approvals <- read_csv(approvals_path, skip = 3, col_types = "cd") |>
  mutate(quarter = floor_date(dmy(DATE), "quarter")) |>
  summarise(approvals = sum(LPMVTVU), months = n(), .by = quarter) |>
  filter(months == 3) |>
  arrange(quarter) |>
  mutate(log_approvals = stl_sa(quarter, log(approvals)))
## The flow of lending: the value of approvals plus Help to Buy equity
## loans, as Credit vs median prices.R adds them, per dwelling in real terms;
## and the average new loan over the UK HPI's average price, a loan-to-value
## of new lending. From October 1997.
help_to_buy <- read_csv(help_to_buy_path, col_types = "cc") |>
  mutate(month = floor_date(my(Date), "month"), htb = parse_number(Value), .keep = "none")
lending <- read_csv(lending_path, skip = 3, col_types = "cd") |>
  mutate(month = floor_date(dmy(DATE), "month"), value = LPMB3C2 * 1e6, .keep = "none") |>
  inner_join(
    read_csv(approvals_path, skip = 3, col_types = "cd") |>
      mutate(month = floor_date(dmy(DATE), "month"), number = LPMVTVU, .keep = "none"),
    join_by(month)
  ) |>
  left_join(help_to_buy, join_by(month)) |>
  mutate(lending = value + replace_na(htb, 0), quarter = floor_date(month, "quarter")) |>
  summarise(lending = sum(lending), number = sum(number), months = n(), .by = quarter) |>
  filter(months == 3) |>
  arrange(quarter) |>
  inner_join(hpi |> filter(RegionName == "United Kingdom") |> select(quarter, lp), join_by(quarter)) |>
  inner_join(macro |> select(quarter, deflator, log_dwellings), join_by(quarter)) |>
  mutate(
    loan_to_value = lending / number / exp(lp),
    v = stl_sa(quarter, log(lending / (deflator / 100))) - log_dwellings, # log real lending per dwelling
    l = stl_sa(quarter, log(loan_to_value)) # log loan-to-value of new lending
  )
frame_credit <- frame_uk |>
  inner_join(approvals |> select(quarter, log_approvals), join_by(quarter)) |>
  inner_join(macro |> select(quarter, log_dwellings), join_by(quarter)) |>
  left_join(lending |> select(quarter, v, l), join_by(quarter)) |>
  mutate(
    a = log_approvals - log_dwellings, # log approvals per dwelling
    L_a = lag(a),
    D_a = a - lag(a),
    L_v = lag(v),
    D_v = v - lag(v),
    L_l = lag(l),
    D_l = l - lag(l)
  )
fit_no_credit <- fit_ecm(frame_credit, credit_start, post_sample[2])
fit_credit <- lm(
  update(formula(fit_no_credit), . ~ . + L_a),
  data = frame_credit |> filter(between(quarter, credit_start, post_sample[2]))
)
credit_vars <- c(levels_vars, "a")
credit_models <- list(
  "Without credit, 1994-2023" = list(fit = fit_no_credit, vars = levels_vars),
  "With mortgage approvals, 1994-2023" = list(fit = fit_credit, vars = credit_vars)
)
imap(credit_models, \(m, name) {
  lr <- long_run(m$fit, m$vars)
  tibble(
    model = name,
    `adj. R²` = summary(m$fit)$adj.r.squared,
    `s.e. (%)` = 100 * sigma(m$fit),
    AIC = AIC(m$fit),
    a = coef(m$fit)[["L_p"]],
    t_a = coef(summary(m$fit))["L_p", "t value"],
    income = lr$estimate[lr$driver == "y"],
    wage_share = lr$estimate[lr$driver == "w"],
    `rate (%)` = 100 * lr$estimate[lr$driver == "r"],
    `rate after 3 years (%)` = rate_response(coef(m$fit), 12)$response[12],
    supply = lr$estimate[lr$driver == "h"],
    credit = if ("a" %in% lr$driver) lr$estimate[lr$driver == "a"] else NA,
    `credit s.e.` = if ("a" %in% lr$driver) lr$se[lr$driver == "a"] else NA,
    `credit t` = if ("L_a" %in% names(coef(m$fit))) coef(summary(m$fit))["L_a", "t value"] else NA
  )
}) |>
  list_rbind() |>
  print()
credit_contrib <- imap(credit_models, \(m, name) {
  contributions(m$fit, frame_credit, credit_start %m-% months(3), lag_polynomials(coef(m$fit), m$vars)) |>
    annual() |>
    mutate(model = name)
}) |>
  list_rbind()
credit_periods <- periods |>
  filter(!str_starts(period, "Beyond")) |>
  cross_join(credit_contrib) |>
  filter(between(quarter, from, to)) |>
  summarise(across(c(actual, income, mortgage, supply, credit, residual), mean), .by = c(period, model)) |>
  arrange(fct(period, levels = periods$period))
print(credit_periods, n = Inf)
credit_contrib |>
  filter(between(quarter, post_chart1_start, post_last)) |>
  summarise(
    `residual's share of the variance of annual growth` = var(residual) / var(actual),
    `sd of the residual (pp)` = sd(residual),
    .by = model
  ) |>
  print()
## The flow of lending, 1998 Q1-2023 Q4: the value of lending per dwelling,
## and its two parts other than the price, the number of approvals and the
## loan-to-value. The value is number x loan-to-value x price, so it carries
## the price itself: its fit is partly circular, and the two parts are the
## cleaner test.
cli::cat_line("\n==== Credit: the flow of lending in the model, 1998 Q1-2023 Q4 ====")
flow_start <- as_date("1998-01-01")
flow_specs <- list(
  "Without credit" = character(),
  "Number of approvals" = "L_a",
  "Value of lending" = "L_v",
  "Loan-to-value" = "L_l",
  "Number and loan-to-value" = c("L_a", "L_l")
)
flow_models <- map(flow_specs, \(extra) {
  rhs <- c("L_p", str_c("L_", levels_vars), "D_y", "D_r", "L_dp", extra)
  list(
    fit = lm(reformulate(rhs, "dp"), data = frame_credit |> filter(between(quarter, flow_start, post_sample[2]))),
    vars = c(levels_vars, str_remove(extra, "^L_")),
    extra = extra
  )
})
flow_contrib <- imap(flow_models, \(m, name) {
  contributions(m$fit, frame_credit, flow_start %m-% months(3), lag_polynomials(coef(m$fit), m$vars)) |>
    annual() |>
    mutate(model = name)
}) |>
  list_rbind()
flow_window <- c(as_date("1999-01-01"), post_last)
imap(flow_models, \(m, name) {
  s <- coef(summary(m$fit))
  part <- flow_contrib |> filter(model == name)
  mean_in <- \(v, from, to) mean(v[between(part$quarter, as_date(from), as_date(to))])
  tibble(
    model = name,
    `adj. R²` = summary(m$fit)$adj.r.squared,
    AIC = AIC(m$fit),
    `credit t` = str_flatten(format(round(s[m$extra, "t value"], 1), nsmall = 1), " | "),
    `rate after 3 years (%)` = rate_response(coef(m$fit), 12)$response[12],
    `residual's share of variance` = with(part |> filter(between(quarter, flow_window[1], flow_window[2])), var(residual) / var(actual)),
    `2008-09 credit` = mean_in(part$credit, "2008-01-01", "2009-10-01"),
    `2008-09 residual` = mean_in(part$residual, "2008-01-01", "2009-10-01"),
    `1999-2007 income` = mean_in(part$income, "1999-01-01", "2007-10-01"),
    `1999-2007 credit` = mean_in(part$credit, "1999-01-01", "2007-10-01")
  )
}) |>
  list_rbind() |>
  print()
## The loan-to-value of new lending around the crash: approvals fell, the
## loans granted did not shrink much relative to prices
lending |>
  filter(between(quarter, as_date("2007-01-01"), as_date("2009-10-01"))) |>
  mutate(`average loan (£)` = lending / number, `loan-to-value (%)` = 100 * loan_to_value) |>
  select(quarter, number, `average loan (£)`, `loan-to-value (%)`) |>
  print()

## Which way: Granger tests on quarterly growth, four lags; from 1995 for
## approvals, from 1999 for the flow series
granger_frame <- frame_credit |>
  mutate(
    !!!map(1:4, \(k) lag(frame_credit$dp, k)) |> set_names(str_c("dp_", 1:4)),
    !!!map(1:4, \(k) lag(frame_credit$D_a, k)) |> set_names(str_c("da_", 1:4)),
    !!!map(1:4, \(k) lag(frame_credit$D_v, k)) |> set_names(str_c("dv_", 1:4)),
    !!!map(1:4, \(k) lag(frame_credit$D_l, k)) |> set_names(str_c("dl_", 1:4))
  ) |>
  filter(quarter <= post_sample[2])
granger <- function(outcome, own, other, from = post_chart1_start) {
  data <- granger_frame |>
    filter(quarter >= from) |>
    drop_na(all_of(c(outcome, own, other)))
  restricted <- lm(reformulate(own, outcome), data = data)
  full <- lm(reformulate(c(own, other), outcome), data = data)
  test <- anova(restricted, full)
  tibble(F = test$F[2], p = test$`Pr(>F)`[2], quarters = nrow(data))
}
flow_from <- as_date("1999-01-01")
bind_rows(
  granger("dp", str_c("dp_", 1:4), str_c("da_", 1:4)) |> mutate(test = "approvals lead prices", .before = 1),
  granger("D_a", str_c("da_", 1:4), str_c("dp_", 1:4)) |> mutate(test = "prices lead approvals", .before = 1),
  granger("dp", str_c("dp_", 1:4), str_c("dv_", 1:4), flow_from) |> mutate(test = "the value of lending leads prices", .before = 1),
  granger("D_v", str_c("dv_", 1:4), str_c("dp_", 1:4), flow_from) |> mutate(test = "prices lead the value of lending", .before = 1),
  granger("dp", str_c("dp_", 1:4), str_c("dl_", 1:4), flow_from) |> mutate(test = "loan-to-value leads prices", .before = 1),
  granger("D_l", str_c("dl_", 1:4), str_c("dp_", 1:4), flow_from) |> mutate(test = "prices lead loan-to-value", .before = 1)
) |>
  print()
## 2007-09, quarter by quarter: approvals, prices, the new-mortgage rate and Bank Rate
frame_credit |>
  filter(between(quarter, as_date("2007-01-01"), as_date("2009-10-01"))) |>
  select(quarter, `approvals, change (%)` = D_a, `real house prices, change (%)` = dp, `new-mortgage rate` = r, `Bank Rate` = bank) |>
  mutate(across(c(`approvals, change (%)`, `real house prices, change (%)`), \(v) 100 * v)) |>
  print()

## ---- The travelling wave paper's price deciles ----

## The same model for each decile, 1995 Q3 to 2026 Q2. Relative growth:
## each decile's annual growth less the mean of the ten, as in the travelling
## wave paper; split into the drivers' part and the residual's
cli::cat_line("\n==== Price deciles of £/m² incl. stamp duty: the model for each, 1995 Q3-2026 Q2 ====")
decile_names <- str_c("Decile ", 1:10)
decile_fits <- map(set_names(decile_names), \(d) {
  frame <- ecm_frame(d)
  fit <- fit_ecm(frame, paper_sample_start, last_quarter)
  list(fit = fit, contrib = contributions(fit, frame, paper_sample_start %m-% months(3)))
})
decile_table <- imap(decile_fits, \(x, d) {
  lr <- long_run(x$fit)
  resp <- rate_response(coef(x$fit), 12)
  tibble(
    decile = d,
    a = coef(x$fit)[["L_p"]],
    t_a = coef(summary(x$fit))["L_p", "t value"],
    f = coef(x$fit)[["L_dp"]],
    income = lr$estimate[lr$driver == "y"],
    wage_share = lr$estimate[lr$driver == "w"],
    `rate, 3 years` = resp$response[12],
    `rate, long run` = 100 * lr$estimate[lr$driver == "r"],
    supply = lr$estimate[lr$driver == "h"],
    `adj. R²` = summary(x$fit)$adj.r.squared
  )
}) |>
  list_rbind()
print(decile_table)
relative <- imap(decile_fits, \(x, d) annual(x$contrib) |> mutate(decile = d)) |>
  list_rbind() |>
  mutate(drivers = income + supply + mortgage) |>
  filter(quarter >= "1996-07-01") |>
  mutate(across(c(actual, drivers, residual), \(v) v - mean(v), .names = "rel_{.col}"), .by = quarter)
relative_fit <- relative |>
  summarise(
    `R² of relative growth on the drivers' part` = 1 - sum((rel_actual - rel_drivers)^2) / sum(rel_actual^2),
    `variance of the drivers' part / actual` = var(rel_drivers) / var(rel_actual),
    `variance of the residual's part / actual` = var(rel_residual) / var(rel_actual),
    `correlation, drivers' part and actual` = cor(rel_drivers, rel_actual)
  )
print(relative_fit)
relative |>
  filter(decile %in% c("Decile 1", "Decile 10")) |>
  select(quarter, decile, rel_actual, rel_drivers) |>
  pivot_wider(names_from = decile, values_from = c(rel_actual, rel_drivers)) |>
  summarise(
    `top less bottom, actual: sd` = sd(`rel_actual_Decile 10` - `rel_actual_Decile 1`),
    `top less bottom, drivers' part: sd` = sd(`rel_drivers_Decile 10` - `rel_drivers_Decile 1`)
  ) |>
  print()
tick("Tables")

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
## Bars at mid-quarter; years marked as in the post
mid_quarter <- \(q) q + days(45)
year_axis <- scale_x_date(
  breaks = as_date(str_c(seq(1995, 2025, 5), "-01-01")),
  date_labels = "%Y",
  expand = expansion(mult = 0.01)
)
stack_long <- function(data, components = c("income", "mortgage", "supply", "residual")) {
  data |>
    pivot_longer(all_of(components), names_to = "component", values_to = "value") |>
    mutate(component = fct(unname(component_labels[component]), levels = unname(component_labels[components])))
}
beyond_line <- geom_vline(
  xintercept = mid_quarter(post_last) + days(45),
  linetype = "dashed",
  colour = "grey45",
  linewidth = 0.3
)

## Chart 1
panels1 <- c(
  Post = "The post (read off its Chart 1): UK HPI, model estimated 1991–2023",
  Replication = "Replication: UK HPI, estimated 1991–2023",
  `£/m²` = "The travelling wave paper's measure: median £/m² incl. stamp duty, England and Wales, estimated 1995–2023"
)
chart1_plot <- chart1_long |>
  filter(quarter >= post_chart1_start) |>
  mutate(panel = fct(unname(panels1[source]), levels = unname(panels1)))
p1 <- ggplot(chart1_plot, aes(mid_quarter(quarter))) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_col(data = stack_long(chart1_plot), aes(y = value, fill = component), width = 70, position = "stack", colour = "white", linewidth = 0.2) +
  geom_line(aes(y = actual, colour = "Real house price growth"), linewidth = 0.6) +
  beyond_line +
  facet_wrap(vars(panel), ncol = 1) +
  scale_fill_manual(values = component_colours) +
  scale_colour_manual(values = c("Real house price growth" = line_colour)) +
  year_axis +
  scale_y_continuous(labels = pct) +
  labs(
    title = "Contributions to annual real house price growth; dashed line: the end of the post's data, 2025 Q1",
    x = NULL, y = "Percentage points", fill = NULL, colour = NULL
  ) +
  theme_paper() +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())
save_png(p1, "Keys to house price growth Chart 1.png")

## Chart 2
panels2 <- c(
  Post = "The post (read off its Chart 2)",
  Replication = "Replication: UK HPI",
  `£/m²` = "Travelling wave paper's £/m² incl. stamp duty"
)
chart2_plot <- chart2_long |>
  filter(source %in% names(panels2)) |>
  mutate(panel = fct(unname(panels2[source]), levels = unname(panels2)))
p2 <- ggplot(chart2_plot, aes(mid_quarter(quarter))) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_col(data = stack_long(chart2_plot), aes(y = value, fill = component), width = 60, position = "stack", colour = "white", linewidth = 0.3) +
  geom_line(aes(y = actual, colour = "Real house price level"), linewidth = 0.7) +
  geom_point(aes(y = actual, colour = "Real house price level"), size = 1) +
  beyond_line +
  facet_wrap(vars(panel), nrow = 1, scales = "free_y") +
  scale_fill_manual(values = component_colours) +
  scale_colour_manual(values = c("Real house price level" = line_colour)) +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y", expand = expansion(mult = 0.02)) +
  scale_y_continuous(labels = pct, breaks = seq(-30, 30, 5)) +
  labs(
    title = "Change in real house prices since 2021 Q3, and the contributions; each panel on its own scale; dashed line: the end of the post's data",
    x = NULL, y = "Per cent", fill = NULL, colour = NULL
  ) +
  theme_paper() +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())
save_png(p2, "Keys to house price growth Chart 2.png")

## The rate effect
response_lines <- list(
  "Replication: UK HPI, 1991–2023" = coef(fit_main),
  "Implied by the post's bars" = post_implied$coefs,
  "UK HPI, from 1995 Q3" = coef(rate_variant_fits[["UK HPI, from 1995 Q3"]]),
  "Travelling wave paper's measure, £/m², from 1995 Q3" = coef(fit_psqm),
  "UK HPI, England and Wales, from 1995 Q3" = coef(rate_variant_fits[["UK HPI, England and Wales, from 1995 Q3"]])
) |>
  imap(\(b, name) rate_response(b, 24) |> mutate(model = name)) |>
  list_rbind() |>
  mutate(model = fct(model, levels = c(
    "Replication: UK HPI, 1991–2023", "Implied by the post's bars", "UK HPI, from 1995 Q3",
    "Travelling wave paper's measure, £/m², from 1995 Q3", "UK HPI, England and Wales, from 1995 Q3"
  )))
## The palette's order from the top line down, so neighbouring lines pass the
## colour-vision checks; the post's implied model dashed near-black
response_colours <- set_names(c("#2a78d6", "#0b0b0b", "#eb6834", "#1baf7a", "#eda100"), levels(response_lines$model))
p3 <- ggplot(response_lines, aes(quarter, response)) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_ribbon(data = band_main, aes(x = quarter, ymin = lo, ymax = hi), inherit.aes = FALSE, fill = "#2a78d6", alpha = 0.12) +
  geom_line(aes(colour = model, linetype = model), linewidth = 0.8) +
  annotate("point", x = post_text$rate_quarter, y = post_text$rate_effect, size = 3, shape = 21, fill = "white", stroke = 1.2) +
  annotate("text", x = post_text$rate_quarter + 0.6, y = post_text$rate_effect + 0.6, hjust = 0, size = label_size,
    label = "The post: −2.5%, fully realised after three years") +
  scale_colour_manual(values = response_colours) +
  scale_linetype_manual(values = set_names(c("solid", "dashed", "solid", "solid", "solid"), levels(response_lines$model))) +
  scale_x_continuous(breaks = seq(0, 24, 4)) +
  scale_y_continuous(labels = pct) +
  labs(
    title = "Real house prices after a permanent 100 bp rise in the mortgage rate; band: 90% for the replication",
    x = "Quarters from the rise", y = "Per cent", colour = NULL, linetype = NULL
  ) +
  theme_paper() +
  theme(legend.position = "bottom", panel.grid.minor = element_blank()) +
  guides(colour = guide_legend(nrow = 2, byrow = TRUE), linetype = guide_legend(nrow = 2, byrow = TRUE))
save_png(p3, "Keys to house price growth rate response.png")

## Bank Rate and the spread
split_plot <- annual(contrib_main) |>
  filter(quarter >= post_chart1_start) |>
  pivot_longer(c(bank_rate, spread), names_to = "part", values_to = "value") |>
  mutate(part = recode_values(part, "bank_rate" ~ "Bank Rate", "spread" ~ "Spread of the new-mortgage rate over Bank Rate"))
p4 <- ggplot(split_plot, aes(mid_quarter(quarter))) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_col(aes(y = value, fill = part), width = 70, position = "stack", colour = "white", linewidth = 0.2) +
  geom_line(data = annual(contrib_main) |> filter(quarter >= post_chart1_start), aes(y = mortgage, colour = "Mortgage rate, replication"), linewidth = 0.6) +
  geom_point(data = post_chart1, aes(y = mortgage, colour = "Mortgage rate, the post's bars"), shape = 21, fill = "white", size = 1.3, stroke = 0.6) +
  beyond_line +
  scale_fill_manual(values = split_colours) +
  scale_colour_manual(values = c("Mortgage rate, replication" = line_colour, "Mortgage rate, the post's bars" = "#52514e")) +
  year_axis +
  scale_y_continuous(labels = pct) +
  labs(
    title = "The mortgage rate's contribution to annual real house price growth, split into Bank Rate and the spread",
    x = NULL, y = "Percentage points", fill = NULL, colour = NULL
  ) +
  theme_paper() +
  theme(legend.position = "bottom", panel.grid.minor = element_blank()) +
  guides(colour = guide_legend(nrow = 1, order = 1), fill = guide_legend(nrow = 1, order = 2))
save_png(p4, "Keys to house price growth Bank Rate.png")

## The price deciles: relative growth, actual and its two parts
heat <- relative |>
  select(quarter, decile, Actual = rel_actual, `Explained by the keys` = rel_drivers, Residual = rel_residual) |>
  pivot_longer(c(Actual, `Explained by the keys`, Residual), names_to = "part", values_to = "value") |>
  mutate(
    part = fct(part, levels = c("Actual", "Explained by the keys", "Residual")),
    decile = fct(decile, levels = decile_names)
  )
p5 <- ggplot(heat, aes(mid_quarter(quarter), decile, fill = value)) +
  geom_tile() +
  facet_wrap(vars(part), ncol = 1) +
  scale_fill_gradient2(
    low = "#2166AC", mid = "white", high = "#B2182B", midpoint = 0,
    limits = c(-12, 12), oob = scales::oob_squish, labels = pct,
    name = "Relative annual growth (pp):\nthe decile's growth less\nthe mean of the ten"
  ) +
  year_axis +
  scale_y_discrete(labels = \(x) str_remove(x, "Decile ")) +
  labs(
    title = str_glue(
      "Price deciles of £/m² incl. stamp duty: the model for each decile, 1995–2026; ",
      "the keys' part explains {scales::label_percent(accuracy = 1)(relative_fit[[1]])} of relative growth"
    ),
    x = NULL, y = "Price decile (10 the highest)"
  ) +
  theme_paper() +
  theme(panel.grid = element_blank(), legend.position = "right")
save_png(p5, "Keys to house price growth price deciles.png")

## Credit: Chart 1 without and with mortgage approvals, on their common sample
panels_credit <- c(
  "Without credit, 1994-2023" = "The post's model, fitted on 1994–2023",
  "With mortgage approvals, 1994-2023" = "With mortgage approvals per dwelling, fitted on 1994–2023"
)
credit_plot <- credit_contrib |>
  filter(quarter >= post_chart1_start) |>
  mutate(panel = fct(unname(panels_credit[model]), levels = unname(panels_credit)))
p6 <- ggplot(credit_plot, aes(mid_quarter(quarter))) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_col(
    data = stack_long(credit_plot, c("income", "mortgage", "supply", "credit", "residual")),
    aes(y = value, fill = component), width = 70, position = "stack", colour = "white", linewidth = 0.2
  ) +
  geom_line(aes(y = actual, colour = "Real house price growth"), linewidth = 0.6) +
  beyond_line +
  facet_wrap(vars(panel), ncol = 1) +
  scale_fill_manual(values = component_colours) +
  scale_colour_manual(values = c("Real house price growth" = line_colour)) +
  year_axis +
  scale_y_continuous(labels = pct) +
  labs(
    title = "Contributions to annual real house price growth, UK HPI; dashed line: the end of the post's data",
    x = NULL, y = "Percentage points", fill = NULL, colour = NULL
  ) +
  theme_paper() +
  theme(legend.position = "bottom", panel.grid.minor = element_blank()) +
  guides(fill = guide_legend(nrow = 1))
save_png(p6, "Keys to house price growth credit.png")
tick("Figures")
