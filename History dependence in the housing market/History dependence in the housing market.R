## Replicating "History dependence in the housing market" (Bracke and
## Tenreyro, Bank Underground, 20 January 2017,
## https://bankunderground.co.uk/2017/01/20/history-dependence-in-the-housing-market/)
## on the price per square metre data of the travelling wave paper, "The
## housing cycle as a travelling wave of relative growth through the price
## distribution" (https://github.com/chris-beech-housing/Housing-Cycle-Travelling-Wave)
##
## The post's Figure 1 compares sellers of similar homes in the same Local
## Authority, year and property type whose owners bought at different times.
## An owner's expected gain is the rise in the Local Authority's house price
## index since the purchase, in bins of 10 log points; for each bin, against
## break-even (-5 to 5), the figure plots the premium in the sale price (upper
## panel) and the change in the annual chance of selling (lower panel). The
## post's Bank of England Staff Working Paper 630 (December 2016, revised July
## 2018) gives the method: repeat sales in the Land Registry Price Paid Data,
## 1995-2014, a property being a postcode, street, number, flat and property
## type; controls for the previous price adjusted for the year bought and for
## the years since purchase; the selling regression on owner-years of a 10%
## sample of properties.
##
## The travelling wave paper's sales file, Data/pp-stampduty-psqm.csv, has no
## address, so this script rebuilds it with addresses from
## Data/datajournal.duckdb, using the pipeline's own steps: Part 3 of PPD EPC
## price per sqm.R (its resolve_ties()), the Local Authority of 1. Match to
## geographies.R and the stamp duty of 2. Stamp Duty.R (its functions). The
## rebuilt sales equal the file's in count and in £/m² in every year and Local
## Authority. Two dependent variables:
##
##   boe   y = log price paid, the post's.
##   psqm  y = log price per square metre including stamp duty, the
##         travelling wave paper's.
##
## Method; this script's own choices marked *:
##   - Expected gain: 100 x (the Local Authority's log index in the sale year
##     - in the purchase year), in log points as in the working paper. * The
##     index is an annual repeat-sales index for each Local Authority, one for
##     each dependent variable, from the window's own pairs (weighted least
##     squares on the mean log change of each purchase-year/sale-year cell).
##     Bins of 10 centred on multiples of 10; -5 to 5 the reference; * losses
##     beyond 25 and gains from 195 grouped.
##   - Price regression: each repeat sale's 100 x y on the gain bins, the
##     previous sale's 100 x y less 100 x its year's index (the previous price
##     adjusted for the year bought) and years-since-purchase dummies, with
##     Local Authority x sale year x property type fixed effects.
##   - Selling regression: * 1 property in 10 (by a hash of its id), a row for
##     each year after its first sale; 100 if it sells that year, else 0; the
##     same regressors, the purchase being the last sale before the year. A
##     linear probability model, as in the working paper.
##   - Standard errors clustered by Local Authority (317).
##   - Windows: sales 1995-2014, the post's; * and 1995 to the last full year.
##   - Specifications, each adding to B, C-F replacing the years since
##     purchase:
##       A  the post's controls, as above.
##       B  * + habitable rooms (1-8 or more, unknown), log floor area, the
##          change in rooms and in log floor area since the purchase (price
##          only: extensions), the 2021 Output Area Classification group, new
##          build at purchase, leasehold, and quarter of purchase (x quarter of
##          sale for prices; the 2018 paper has the last three).
##       C  B with purchase year x sale year effects, the 2018 paper's control.
##       D  * B with Local Authority price decile x purchase year x sale year
##          effects; deciles of the Local Authorities' mean £/m² incl. stamp
##          duty in 1995-96. The travelling wave across places: the gain is
##          then identified only between places of similar price.
##       E  * B with price decile within the Local Authority x purchase year x
##          sale year effects; the decile of the purchase's £/m² incl. stamp
##          duty among its Local Authority's sales that year. The travelling
##          wave through the price distribution within places: an area-wide
##          index misstates the gain of homes whose part of the distribution
##          grew faster or slower than their area. (A national decile would
##          mix the Local Authority's price level at purchase into the decile
##          and so into the gain's comparison; it moved the large-gain
##          coefficients to +4% and above, an artefact.)
##       F  * B with the effects of both D and E.
##   - * A check on the EPC match: specification A on all Price Paid sales
##     (log price paid), the post's own data.
##   - The post's Figure 3 and its contribution of history dependence to the
##     fall in sales from 2001-07 to 2008-14.
##
## Code: tidyverse throughout, except the numerical core (la_index(),
## indicators(), fit_fe()), which is base R and Matrix sparse algebra because
## the tidyverse has no equivalent; its comments say what each step does.
##
## HOW TO RUN
##   From a fresh R session: source this file (RStudio). It takes about
##   18 minutes and 18 GB of memory at its peak (the 52 regressions take all
##   but a minute of it).
##
## OUTPUTS
##   In the Figures folder beside this script, 2400 x 1736 px like
##   every figure of the travelling wave paper:
##     History dependence Figure 1.png         the post's Figure 1
##     History dependence controls.png         specifications A and B
##     History dependence price deciles.png    specifications B to F
##     History dependence beyond the post.png  to the last full year
##     History dependence gains.png            the post's Figure 3
##   Tables printed to the console: the checks, each figure's numbers beside
##   the post's, and the contribution to the fall in sales.
##
## RESULTS ON 2026-11-28, data to September 2026, full years to 2025 (the
## post's values in brackets, read off its Figure 1)
##   Checks. The rebuilt 24,688,019 EPC-matched sales equal the travelling
##     wave paper's file in count in all 10,144 year x Local Authority cells,
##     and in £/m² to 1e-14. 12.7 million properties; 6.1 million repeat sales
##     to 2014 and 11.6 million to 2025; 9.7 and 21.6 million owner-years in
##     the panel.
##     All Price Paid sales: 29.8 million, 16.1 million properties, 7.6 and
##     13.3 million repeat sales. No X'X needed the ridge. Coefficient on the
##     adjusted previous price 0.73 (price paid), 0.63 (£/m²).
##   Figure 1, specification A, 1995-2014; all Price Paid sales | EPC-matched,
##   price paid | EPC-matched, £/m²:
##     Price, losses of 15-25: +2.4 | +2.5 | +2.0 (+2.4); of 5-15: +1.5 | +1.4
##       | +1.0 (+0.8). Gains: the discount peaks at -2.4 | -2.3 | -2.2 for
##       45-55 (-9.4) and fades to zero beyond 100 (-11 to -12), as the 2018
##       paper found without property fixed effects.
##     Selling, losses of 15-25: -0.94 | -0.94 | -0.86 pp (-0.80); of 5-15:
##       -0.62 | -0.49 | -0.47 (-0.41). Gains: a hump, +1.00 | +0.68 | +0.67
##       for 35-45 (+1.52), back to zero for 85-95 in all sales (+0.41) but
##       down to -1.6 | -1.7 for 115-125 in the EPC-matched sales (-0.07).
##   Selling rates, 2001-07 and 2008-14: all sales 7.70% and 3.29%, the 2018
##     paper's 7.7 and 3.3 (the post: 7 and 3); EPC-matched sales 8.51 and
##     4.24, since EPCs exist only for homes sold or let since 2008. History
##     dependence explains -0.30 pp of the -4.41 pp fall in all sales (the
##     post: -0.4 of -4; the 2018 paper: -1.4 of -4.4), -0.15 in the
##     EPC-matched sales. From 2008-14 to 2015-25 the rate rose by 0.35 pp,
##     +0.23 of it from history dependence.
##   Controls (B): rooms, floor area and other factors move little; price,
##     losses of 15-25 +1.8 (price paid), +1.7 (£/m²); selling unchanged.
##   Price-decile tests, 1995-2014, price paid; C (national purchase year x
##   sale year) | D (Local Authority deciles) | E (deciles within the Local
##   Authority) | F (both), with 95% half-widths for D:
##     Price, losses of 15-25:   +2.2 | +0.4 (0.65) | +1.6 | +0.0
##     Price, gains of 35-45:    -2.3 | -2.2 (0.40) | -2.5 | -2.3
##     Selling, losses of 15-25: -1.37 | -0.63 (0.21) | -1.37 | -0.63
##     Selling, gains of 35-45:  +1.31 | +0.40 (0.26) | +1.31 | +0.40
##     Within places of similar price (D) most of the price premium for losses
##     goes and the selling effects halve; the discount for gains stays. E
##     changes little, and nothing for selling: deciles within each Local
##     Authority split every Local Authority alike, so they are nearly
##     orthogonal to its gain. The £/m² version is within 0.15 of these.
##   Beyond the post's data, 1995-2025 (B): the price premium for losses holds
##     (+1.9 for 15-25) and the discount for gains shrinks (-1.3 for 35-45);
##     the selling hump goes (-0.1 for 35-45) and long-held homes sell less
##     (-1.9 for 115-125). With D: price, losses +1.1; selling, losses -0.81.

library(tidyverse)
library(DBI)
library(duckdb)
library(jsonlite) # fromJSON(), used by the stamp duty functions of 2. Stamp Duty.R
library(Matrix) # sparse matrices for the fixed-effects regressions

options(scipen = 100, width = 200, pillar.sigfig = 7) # tables show their rounded values in full

setwd("/Users/chrisbeech/Documents/UK housing analysis")

## ---- Settings ----

db_path <- "Data/datajournal.duckdb" # opened read-only
onspd_path <- "Data/ONSPD_AUG_2026_UK.csv"
la_names_path <- "Data/Local_Authority_Districts_(April_2025)_Names_and_Codes_in_the_UK_v2.csv"
region_path <- "Data/Local_Authority_District_to_Region_(April_2025)_Lookup_in_EN_v2.csv"
missing_la_path <- "Data/Mappings for missing Local Authority.csv"
psqm_path <- "Data/pp-stampduty-psqm.csv" # the travelling wave paper's sales: the rebuilt ones are checked against it
out_dir <- "Bank of England replication/History dependence in the housing market/Figures"

first_year <- 1995
post_last_year <- 2014 # the post's last year of sales
panel_share <- 10 # the selling panel keeps 1 property in panel_share
duckdb_memory <- "10GB"

## The two dependent variables, the samples, the specifications and the two
## outcomes, as the charts label them
versions <- c(boe = "Price paid", psqm = "£/m² incl. stamp duty")
samples <- c(psqm = "EPC-matched sales", ppd = "All Price Paid sales")
specs <- c(
  A = "The post's controls",
  B = "+ rooms, floor area and other factors",
  C = "+ purchase year × sale year",
  D = "+ Local Authority price decile × purchase year × sale year",
  E = "+ price decile within the Local Authority × purchase year × sale year",
  F = "+ both decile effects, D and E"
)
outcomes <- c(
  price = "Sale price, %",
  sell = "Chance of selling in a year, pp"
)

## The post's Figure 1, read off its chart to about 0.2 (price) and 0.05
## (selling), with the ends of its whiskers; bins by their midpoint / 10
post_fig1 <- tibble(
  bin = c(-2, -1, 1:12),
  price = c(2.4, 0.8, -3.3, -5.9, -7.8, -8.7, -9.4, -9.8, -10.0, -10.3, -10.7, -11.1, -11.6, -12.3),
  price_lo = c(1.3, -0.2, -4.5, -7.7, -10.3, -11.7, -12.6, -13.3, -13.7, -14.6, -15.1, -16.2, -17.1, -18.2),
  price_hi = c(3.6, 1.8, -2.0, -4.0, -5.4, -5.8, -6.3, -6.1, -6.3, -6.1, -6.1, -6.1, -6.1, -6.5),
  sell = c(-0.80, -0.41, 0.12, 0.89, 1.42, 1.52, 1.42, 1.08, 0.84, 0.60, 0.41, 0.17, -0.02, -0.07),
  sell_lo = c(-1.16, -0.58, -0.05, 0.39, 0.87, 0.82, 0.72, 0.48, 0.29, 0.10, -0.05, -0.34, -0.58, -0.72),
  sell_hi = c(-0.43, -0.24, 0.29, 1.35, 2.02, 2.17, 2.07, 1.69, 1.40, 1.06, 0.92, 0.72, 0.58, 0.53)
)
## The post's text: average annual selling probability 7% in 2001-07 and 3%
## in 2008-14, of which history dependence explains 0.4 percentage points
## (the 2018 paper: 7.7%, 3.3% and 1.4)
post_rates <- tibble(
  source = c("post", "2018 paper"),
  rate_2001_07 = c(7, 7.7),
  rate_2008_14 = c(3, 3.3),
  contribution = c(-0.4, -1.4)
)

post_long <- bind_rows(
  post_fig1 |> select(bin, est = price, lo = price_lo, hi = price_hi) |> mutate(outcome = "price"),
  post_fig1 |> select(bin, est = sell, lo = sell_lo, hi = sell_hi) |> mutate(outcome = "sell")
) |>
  mutate(series = "Post")

## Number format for the charts' vertical axes
fmt_1dp <- scales::label_number(accuracy = 0.1, style_negative = "minus")

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

t_start <- Sys.time()
tick <- function(what) cli::cat_line(what, ": ", format(round(Sys.time() - t_start, 1)))

## ---- Definitions from the pipeline and Main analysis.R, without running them ----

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

## The travelling wave paper's theme, figure size and text size
load_defs("Main analysis.R", c("theme_paper", "graph_px", "graph_res", "label_size"))
## The choice of one EPC per sale, and the stamp duty
load_defs("PPD EPC price per sqm.R", "resolve_ties")
load_defs("2. Stamp Duty.R", c("convert_json_columns", "join_stamp_duty", "calculate_stamp_duty"))

## ---- Data: the sales with their addresses ----

con <- dbConnect(duckdb::duckdb())
run_sql <- function(sql) invisible(dbExecute(con, sql))
run_sql(str_glue("ATTACH '{db_path}' AS db (READ_ONLY)"))
run_sql(str_glue("SET memory_limit = '{duckdb_memory}'"))
run_sql(str_glue("SET temp_directory = '{tempdir()}'")) # not the project folder

## As Main analysis.R: drop the month of the last Date of Transfer in the
## Price Paid Data, the only month still too incomplete to use. The windows
## end in the post's last year and the last full year
last_month <- dbGetQuery(con, "SELECT CAST(max(dateoftransfer) AS DATE) AS d FROM db.transactions")$d |>
  floor_date("month") %m-% months(1)
last_full_year <- year(last_month %m+% months(1)) - 1
windows <- c(post = post_last_year, full = last_full_year)
window_labels <- c(post = str_c(first_year, "–", post_last_year), full = str_c(first_year, "–", last_full_year))
cli::cat_line("Last complete month: ", format(last_month, "%B %Y"), "; windows: ", str_flatten_comma(window_labels))

## Part 3 of PPD EPC price per sqm.R, keeping each sale's address: each
## transaction's candidate EPCs, one chosen by resolve_ties() where several
## match, and the same data quality filters
run_sql("
  CREATE TEMP TABLE tran_casa_epc AS
  SELECT
    c.transactionid, t.price, CAST(t.dateoftransfer AS DATE) AS dateoftransfer, t.postcode,
    t.paon, t.saon, t.street, t.county, t.district, t.propertytype, t.categorytype, t.oldnew,
    t.duration, e.id, e.tfarea, e.numberrooms, e.inspectiondate, e.lodgementdate,
    abs(e.inspectiondate - CAST(t.dateoftransfer AS DATE)) AS abs_inspection_diff,
    abs(e.lodgementdate - CAST(t.dateoftransfer AS DATE)) AS abs_lodgement_diff,
    count(*) OVER (PARTITION BY c.transactionid) AS n_epc
  FROM db.casa c
  JOIN db.transactions t USING (transactionid)
  JOIN db.epc e USING (id)
")
run_sql(str_c("CREATE TEMP TABLE ties_before AS ", resolve_ties(
  "SELECT * FROM tran_casa_epc
   WHERE n_epc > 1 AND tfarea IS NOT NULL AND tfarea > 0 AND inspectiondate <= dateoftransfer"
)))
run_sql(str_c("CREATE TEMP TABLE ties_after AS ", resolve_ties(
  "SELECT * FROM tran_casa_epc
   WHERE n_epc > 1 AND tfarea IS NOT NULL AND tfarea > 0 AND inspectiondate > dateoftransfer
     AND transactionid NOT IN (SELECT transactionid FROM ties_before)"
)))
run_sql("CREATE TEMP MACRO known(x) AS (x IS NOT NULL AND NOT isnan(x))")
run_sql("
  CREATE TEMP TABLE matched AS
  WITH ppd AS (
    SELECT * FROM tran_casa_epc WHERE n_epc = 1
    UNION ALL SELECT * FROM ties_before
    UNION ALL SELECT * FROM ties_after
  ),
  fields AS (SELECT *, price / tfarea AS priceper, tfarea / numberrooms AS floorper FROM ppd)
  SELECT
    transactionid, dateoftransfer, postcode, paon, saon, street, county, district, propertytype,
    oldnew, duration, price, tfarea, numberrooms
  FROM fields
  WHERE known(priceper) AND NOT (
    (known(numberrooms) AND numberrooms > 20) OR
    (known(tfarea) AND tfarea < 10) OR
    (known(tfarea) AND tfarea > 1000) OR
    (known(priceper) AND priceper > 60000) OR
    (known(floorper) AND floorper < 5) OR
    (known(floorper) AND floorper > 250)
  )
")
run_sql("DROP TABLE tran_casa_epc; DROP TABLE ties_before; DROP TABLE ties_after")

## The Local Authority, country and region of 1. Match to geographies.R: the
## postcode's in the ONS Postcode Directory, otherwise the manual mapping of
## the sale's county, then district; the Isles of Scilly and the Scottish
## Borders left out. Its 2021 Output Area Classification too
run_sql(str_glue("
  CREATE TEMP TABLE onspd AS
  SELECT pcds, lad26cd, oac21ind FROM read_csv('{onspd_path}', all_varchar = true)
"))
run_sql(str_glue("CREATE TEMP TABLE la_names AS SELECT LAD25CD, LAD25NM FROM read_csv('{la_names_path}', all_varchar = true)"))
run_sql(str_glue("CREATE TEMP TABLE region_names AS SELECT LAD25CD, RGN25NM FROM read_csv('{region_path}', all_varchar = true)"))
run_sql(str_glue("CREATE TEMP TABLE missing_la AS SELECT * FROM read_csv('{missing_la_path}', all_varchar = true)"))
geography <- function(from) {
  str_glue("
    WITH g AS (
      SELECT
        m.*, o.lad26cd, o.oac21ind,
        coalesce(n.LAD25NM, mc.LA, md.LA) AS la,
        coalesce(left(o.lad26cd, 1), mc.\"Country code\", md.\"Country code\") AS country,
        coalesce(mc.Region, md.Region) AS region_manual
      FROM {from} m
      LEFT JOIN onspd o ON m.postcode = o.pcds
      LEFT JOIN la_names n ON o.lad26cd = n.LAD25CD
      LEFT JOIN missing_la mc ON m.county = mc.\"County or District\"
      LEFT JOIN missing_la md ON m.district = md.\"County or District\"
    )
    SELECT
      g.* EXCLUDE (region_manual),
      CASE
        WHEN country = 'W' THEN 'Wales'
        WHEN r.RGN25NM IS NOT NULL THEN r.RGN25NM
        ELSE region_manual
      END AS region
    FROM g
    LEFT JOIN region_names r ON g.lad26cd = r.LAD25CD
    WHERE la IS NOT NULL AND la NOT IN ('Isles of Scilly', 'Scottish Borders')
  ")
}
run_sql(str_c("CREATE TEMP TABLE matched_geo AS ", geography("matched")))

## Stamp duty as 2. Stamp Duty.R: England and Wales's regimes, and Wales's
## own from April 2018; sales in neither (not E or W) dropped
stamp_duty_of <- function(sales) {
  regimes_ew <- read_csv("Data/England and Wales Stamp Duty.csv", show_col_types = FALSE) |>
    convert_json_columns("EW")
  regimes_w <- read_csv("Data/Wales Stamp Duty.csv", show_col_types = FALSE) |>
    convert_json_columns("W")
  bind_rows(
    sales |>
      filter(
        (Country %in% c("E", "W") & `Date of Transfer` < "2018-04-01") |
          (Country == "E" & `Date of Transfer` >= "2018-04-01")
      ) |>
      join_stamp_duty(regimes_ew),
    sales |>
      filter(Country == "W" & `Date of Transfer` >= "2018-04-01") |>
      join_stamp_duty(regimes_w)
  ) |>
    group_by(regime_id) |>
    mutate(stamp_duty = calculate_stamp_duty(Price, thresholds[[1]], tax_rates[[1]], cum_tax[[1]], slab[1])) |>
    ungroup() |>
    filter(!is.na(stamp_duty)) |>
    select(transactionid, stamp_duty)
}
stamp_duty <- dbGetQuery(con, "
  SELECT transactionid, dateoftransfer AS \"Date of Transfer\", country AS Country, price AS Price
  FROM matched_geo
") |>
  as_tibble() |>
  stamp_duty_of()
duckdb_register(con, "stamp_duty", stamp_duty)

## The EPC-matched sales, a property being a postcode, PAON, SAON, street and
## property type as in the working paper; own_decile is the decile of the
## sale's £/m² incl. stamp duty among its Local Authority's sales that year
run_sql("
  CREATE TEMP TABLE sales AS
  SELECT
    s.transactionid,
    dense_rank() OVER (ORDER BY s.postcode, s.paon, s.saon, s.street, s.propertytype) AS pid,
    s.dateoftransfer AS date, year(s.dateoftransfer) AS yr, quarter(s.dateoftransfer) AS qtr,
    CAST(s.propertytype AS VARCHAR) AS type, s.oldnew, s.duration, s.price, s.tfarea,
    s.numberrooms, s.la, s.region, left(s.oac21ind, 2) AS oac_group,
    (s.price + d.stamp_duty) / s.tfarea AS psqm,
    ntile(10) OVER (
      PARTITION BY s.la, year(s.dateoftransfer)
      ORDER BY (s.price + d.stamp_duty) / s.tfarea, s.transactionid -- ties in a fixed order
    ) AS own_decile
  FROM matched_geo s
  JOIN stamp_duty d USING (transactionid)
")
duckdb_unregister(con, "stamp_duty")
rm(stamp_duty)
tick("EPC-matched sales rebuilt")

## Check: the rebuilt sales against the travelling wave paper's file, in
## count and in the sum of £/m² incl. stamp duty in each year and Local
## Authority
check <- dbGetQuery(con, str_glue("
  WITH a AS (SELECT yr, la, count(*) AS n, sum(psqm) AS s FROM sales GROUP BY ALL),
  b AS (
    SELECT year(\"Date of Transfer\") AS yr, \"Local Authority\" AS la, count(*) AS n,
           sum(Price_inc_Stamp_Duty) AS s
    FROM read_csv('{psqm_path}') GROUP BY ALL
  )
  SELECT
    count(*) AS cells, sum(coalesce(a.n, 0)) AS rebuilt, sum(coalesce(b.n, 0)) AS paper,
    sum(abs(coalesce(a.n, 0) - coalesce(b.n, 0))) AS count_differences,
    max(abs(coalesce(a.s, 0) - coalesce(b.s, 0)) / coalesce(b.s, 1)) AS largest_relative_gap
  FROM a FULL JOIN b USING (yr, la)
")) |>
  as_tibble()
cli::cat_line("\n", "Rebuilt sales against ", psqm_path, ", by year and Local Authority")
print(check)
if (check$count_differences > 0 || check$largest_relative_gap > 1e-9) {
  cli::cli_warn("The rebuilt sales differ from {psqm_path}")
}

## All Price Paid sales (category A, not Other), with no EPC match: the post's
## own data, for the check on the EPC match
run_sql(str_c(
  "CREATE TEMP TABLE ppd_geo AS ",
  geography("(SELECT *, CAST(dateoftransfer AS DATE) AS date FROM db.transactions)")
))
run_sql("
  CREATE TEMP TABLE ppd_sales AS
  SELECT
    transactionid,
    dense_rank() OVER (ORDER BY postcode, paon, saon, street, propertytype) AS pid,
    date, year(date) AS yr, quarter(date) AS qtr, CAST(propertytype AS VARCHAR) AS type,
    oldnew, duration, price, la
  FROM ppd_geo WHERE country IN ('E', 'W')
")
run_sql("DROP TABLE matched; DROP TABLE matched_geo; DROP TABLE ppd_geo")
tick("all Price Paid sales")

## ---- Data: repeat sales, index cells and the owner-year panel ----

## Each sale with the property's previous sale, to the last full year
pairs_sql <- function(table, cols, cols_s) {
  lags <- str_flatten_comma(str_c("lag(", cols_s, ") OVER w AS ", cols_s, "_s"))
  str_glue("
    SELECT * FROM (
      SELECT {cols}, yr AS t, qtr, {lags}
      FROM {table}
      WINDOW w AS (PARTITION BY pid ORDER BY date, transactionid)
    )
    WHERE yr_s IS NOT NULL AND t <= {last_full_year}
  ")
}
## Cells for the repeat-sales indices: the mean log change in each Local
## Authority, purchase year and sale year
cells_sql <- function(pairs, dvs) {
  changes <- str_flatten_comma(str_c("avg(ln(", dvs, ") - ln(", dvs, "_s)) AS d_", names(dvs)))
  str_glue("
    SELECT la, yr_s AS s, t, count(*) AS n, {changes}
    FROM ({pairs}) WHERE yr_s < t GROUP BY ALL
  ")
}
## Owner-years for 1 property in panel_share: an ownership spell from each
## sale (the last in its year) to the next, with a row for each year after the
## sale; sold in the year of the next sale
panel_sql <- function(table, cols) {
  str_glue("
    WITH ps AS (
      SELECT * FROM {table}
      WHERE hash(pid) % {panel_share} = 0
      QUALIFY row_number() OVER (PARTITION BY pid, yr ORDER BY date DESC, transactionid DESC) = 1
    ),
    spells AS (SELECT *, lead(yr) OVER (PARTITION BY pid ORDER BY yr) AS next_yr FROM ps)
    SELECT
      {cols}, yr AS yr_s, qtr AS qtr_s,
      unnest(generate_series(yr + 1, least(coalesce(next_yr, {last_full_year}), {last_full_year}))) AS t,
      next_yr
    FROM spells
  ")
}
## The pairs and owner-years go to parquet files in R's temporary folder, to
## be read back one sample and outcome at a time, which keeps memory down
psqm_pairs_sql <- pairs_sql(
  "sales",
  cols = "la, type, oac_group, price, psqm, tfarea, numberrooms, duration",
  cols_s = c("yr", "qtr", "price", "psqm", "tfarea", "numberrooms", "oldnew", "own_decile")
)
ppd_pairs_sql <- pairs_sql(
  "ppd_sales",
  cols = "la, type, price, duration",
  cols_s = c("yr", "qtr", "price", "oldnew")
)
data_sql <- list(
  psqm_price = psqm_pairs_sql,
  psqm_sell = panel_sql(
    "sales",
    "la, type, oac_group, price AS price_s, psqm AS psqm_s, tfarea AS tfarea_s,
     numberrooms AS rooms_s, oldnew AS oldnew_s, duration, own_decile AS decile_s"
  ),
  ppd_price = ppd_pairs_sql,
  ppd_sell = panel_sql("ppd_sales", "la, type, price AS price_s, oldnew AS oldnew_s, duration")
)
data_files <- map_chr(set_names(names(data_sql)), \(x) file.path(tempdir(), str_c(x, ".parquet")))
iwalk(data_sql, \(sql, x) run_sql(str_glue("COPY ({sql}) TO '{data_files[[x]]}' (FORMAT parquet)")))
cells <- list(
  psqm = dbGetQuery(con, cells_sql(psqm_pairs_sql, c(boe = "price", psqm = "psqm"))) |> as_tibble(),
  ppd = dbGetQuery(con, cells_sql(ppd_pairs_sql, c(boe = "price"))) |> as_tibble()
)

## One sample's pairs (prices) or owner-years (selling), with the names the
## regressions use; sold is 100 in the year of the next sale
load_data <- function(sample, outcome) {
  con <- dbConnect(duckdb::duckdb())
  on.exit(dbDisconnect(con, shutdown = TRUE))
  d <- dbGetQuery(con, str_glue("SELECT * FROM read_parquet('{data_files[[str_c(sample, '_', outcome)]]}')")) |>
    as_tibble() |>
    rename(s = yr_s) |>
    rename(any_of(c(rooms = "numberrooms", rooms_s = "numberrooms_s", decile_s = "own_decile_s")))
  if (outcome == "sell") {
    d <- d |>
      mutate(sold = 100 * (!is.na(next_yr) & t == next_yr)) |>
      select(-next_yr)
  }
  d
}

## Local Authority price deciles: the mean log £/m² incl. stamp duty of each
## Local Authority's sales in 1995-96
la_deciles <- dbGetQuery(con, "SELECT la, avg(ln(psqm)) AS lpsqm FROM sales WHERE yr <= 1996 GROUP BY la") |>
  as_tibble() |>
  mutate(la_decile = ntile(lpsqm, 10))

counts <- dbGetQuery(con, "
  SELECT 'EPC-matched' AS sample, count(*) AS sales, count(DISTINCT pid) AS properties FROM sales
  UNION ALL
  SELECT 'All Price Paid', count(*), count(DISTINCT pid) FROM ppd_sales
") |>
  as_tibble()
dbDisconnect(con, shutdown = TRUE)
tick("pairs, cells and panels")

## ---- The numerical core: indices and fixed-effects regressions ----

## Repeat-sales index for each Local Authority to last_year: weighted least
## squares of the mean log change in each (purchase year, sale year) cell on
## +1 in the sale year's column and -1 in the purchase year's, weighted by the
## cell's pairs; the first year is the base, 0. Years no pair touches are NA
la_index <- function(cells, last_year, d) {
  years <- (first_year + 1):last_year
  cells |>
    filter(t <= last_year) |>
    nest(.by = la) |>
    mutate(index = map(data, \(c) {
      x <- matrix(0, nrow(c), length(years)) # base R: the cells' design matrix
      x[cbind(seq_len(nrow(c)), match(c$t, years))] <- 1
      from <- match(c$s, years)
      x[cbind(which(!is.na(from)), from[!is.na(from)])] <- -1
      fit <- lm.wfit(x, c[[d]], w = c$n)
      tibble(yr = c(first_year, years), delta = c(0, unname(fit$coefficients)))
    })) |>
    select(-data) |>
    unnest(index)
}

## Bins of expected gain, by midpoint / 10: 0 is -5 to 5, the reference; -3
## all losses beyond 25 and 20 all gains from 195
bin_of <- function(g) pmin(pmax(floor((g + 5) / 10), -3), 20)
bin_label <- function(b) {
  case_when(
    b == -3 ~ "below -25",
    b == 20 ~ "195 or more",
    .default = str_glue("{10 * b - 5} to {10 * b + 5}")
  ) |>
    str_replace_all("-", "−")
}

## Sparse indicator columns (base R and Matrix): one for each level of key,
## less those in drop, named prefix and the level
indicators <- function(key, prefix, drop = NULL) {
  lev <- setdiff(sort(unique(key)), drop)
  j <- match(key, lev)
  keep <- !is.na(j)
  sparseMatrix(
    i = which(keep), j = j[keep], x = 1,
    dims = c(length(key), length(lev)),
    dimnames = list(NULL, str_c(prefix, lev))
  )
}
## The most common level of key within each group: the reference left out of
## a set of indicators that would otherwise add up to some of the fixed
## effects (one level a group)
most_common <- function(key, group = 1L) {
  tibble(key, group) |>
    count(group, key) |>
    slice_max(n, n = 1, with_ties = FALSE, by = group) |>
    pull(key)
}
numeric_cols <- function(d, cols) {
  Matrix(as.matrix(d[cols]), sparse = TRUE, dimnames = list(NULL, cols))
}

## OLS of y on X, whose first block is the Local Authority x year x type
## fixed effects, solved exactly from the normal equations X'X b = X'y with a
## sparse Cholesky factor of X'X (Matrix); standard errors of the reported
## coefficients clustered by cluster, with Stata's small-sample factor
fit_fe <- function(y, X, cluster, report = "^bin|^r$") {
  XtX <- crossprod(X)
  ch <- tryCatch(
    Cholesky(XtX, perm = TRUE, LDL = FALSE),
    error = \(e) {
      cli::cli_warn("X'X is singular: 1e-8 added to its diagonal")
      Cholesky(XtX, perm = TRUE, LDL = FALSE, Imult = 1e-8)
    }
  )
  b <- as.vector(solve(ch, crossprod(X, y)))
  u <- y - as.vector(X %*% b)
  k <- which(str_detect(colnames(X), report))
  # The reported coefficients' columns of (X'X)^-1; each observation's score
  # (its row of X (X'X)^-1 times its residual) summed within clusters gives
  # the middle of the sandwich
  e_k <- matrix(0, ncol(X), length(k))
  e_k[cbind(k, seq_along(k))] <- 1
  z <- as.matrix(solve(ch, e_k))
  scores <- map(seq_along(k), \(m) rowsum(as.vector(X %*% z[, m]) * u, cluster)) |>
    reduce(cbind)
  g <- nrow(scores)
  n <- length(y)
  v <- crossprod(scores) * g / (g - 1) * (n - 1) / (n - ncol(X))
  tibble(
    term = colnames(X)[k], est = b[k], se = sqrt(diag(v)),
    n = n, clusters = g, params = ncol(X), y_mean = mean(y)
  )
}

## ---- Regressions ----

## The data for one window and dependent variable: each sale or owner-year
## with its expected gain, bin and adjusted previous price
prepare <- function(d, cells, window, version) {
  last <- windows[[window]]
  index <- la_index(cells, last, str_c("d_", version))
  d |>
    filter(t <= last) |>
    mutate(y_s = 100 * log(if (version == "boe") price_s else psqm_s)) |>
    left_join(index |> rename(s = yr, delta_s = delta), join_by(la, s)) |>
    left_join(index |> rename(t = yr, delta_t = delta), join_by(la, t)) |>
    left_join(la_deciles |> select(la, la_decile), join_by(la)) |>
    mutate(
      gain = 100 * (delta_t - delta_s),
      bin = bin_of(gain),
      r = y_s - 100 * delta_s
    ) |>
    filter(!is.na(gain), !is.na(la_decile))
}

## The design matrix for a specification
design <- function(d, spec, outcome) {
  blocks <- list(
    cell = indicators(vctrs::vec_group_id(select(d, la, t, type)), "cell"),
    bin = indicators(d$bin, "bin", drop = 0),
    r = numeric_cols(d, "r")
  )
  if (spec != "A") {
    rooms <- coalesce(as.character(pmin(d$rooms, 8)), "unknown")
    oac <- coalesce(d$oac_group, "unknown")
    blocks <- c(blocks, list(
      rooms = indicators(rooms, "rooms", drop = most_common(rooms)),
      oac = indicators(oac, "oac", drop = most_common(oac)),
      quarters = indicators(d$quarters, "quarters", drop = most_common(d$quarters)),
      hedonic = numeric_cols(d, c(
        "log_area", "new_s", "lease",
        if (outcome == "price") c("d_log_area", "d_rooms")
      ))
    ))
  }
  ## The timing effects, each set less the references that would make it add
  ## up to other columns: one purchase year in each sale year (C), in each
  ## Local Authority decile and sale year (D); one decile and purchase year in
  ## each sale year (E); with D, one decile in each purchase and sale year (F)
  key_st <- d$s * 1e4 + d$t
  decile_la <- \(drop_in) {
    key <- d$la_decile * 1e8 + key_st
    indicators(key, "dst", drop = most_common(key, drop_in))
  }
  decile_own <- \(drop_in) {
    key <- d$decile_s * 1e8 + key_st
    indicators(key, "est", drop = most_common(key, drop_in))
  }
  blocks$timing <- switch(spec,
    A = ,
    B = indicators(d$t - d$s, "hold", drop = most_common(d$t - d$s)),
    C = indicators(key_st, "st", drop = most_common(key_st, d$t)),
    D = decile_la(d$la_decile * 1e4 + d$t),
    E = decile_own(d$t),
    F = cbind(decile_la(d$la_decile * 1e4 + d$t), decile_own(key_st))
  )
  reduce(blocks, cbind)
}

## The controls each outcome needs: for prices, the current sale's rooms,
## floor area and tenure and their change since the purchase; for selling,
## the purchase's
controls <- function(d, outcome, sample) {
  d <- d |> mutate(new_s = as.numeric(oldnew_s == "Y"), lease = as.numeric(duration == "L"))
  if (sample == "ppd") {
    return(d)
  }
  if (outcome == "price") {
    d |>
      mutate(
        log_area = log(tfarea),
        d_log_area = log(tfarea) - log(tfarea_s),
        d_rooms = coalesce(rooms - rooms_s, 0),
        quarters = qtr_s * 10 + qtr
      )
  } else {
    d |> mutate(rooms = rooms_s, log_area = log(tfarea_s), quarters = qtr_s)
  }
}

## Every regression: the EPC-matched sales with both dependent variables, all
## specifications, both windows and both outcomes; all Price Paid sales with
## log price paid and specification A
jobs <- bind_rows(
  expand_grid(sample = "psqm", version = names(versions), spec = names(specs)),
  tibble(sample = "ppd", version = "boe", spec = "A")
) |>
  expand_grid(window = names(windows), outcome = names(outcomes))

## The shares of owner-years in each bin and the selling rate, by period, for
## the post's Figure 3 and its contribution calculation (specification A)
periods <- tibble(
  period = c("2001–07", "2008–14", str_c("2015–", str_sub(last_full_year, 3, 4))),
  from = c(2001, 2008, 2015),
  to = c(2007, 2014, last_full_year)
)
gain_shares <- list()

results <- jobs |>
  nest(.by = c(sample, outcome), .key = "todo") |>
  pmap(\(sample, outcome, todo) {
    data <- load_data(sample, outcome)
    todo |>
      pmap(\(version, spec, window) {
        tick(str_glue("{samples[[sample]]}, {versions[[version]]}, {window_labels[[window]]}, {outcome}, {spec}"))
        d <- prepare(data, cells[[sample]], window, version) |>
          controls(outcome, sample)
        y <- if (outcome == "price") {
          100 * log(if (version == "boe") d$price else d$psqm)
        } else {
          d$sold
        }
        if (outcome == "sell" && spec == "A") {
          gain_shares[[str_c(sample, version, window, sep = "_")]] <<- d |>
            inner_join(periods, join_by(between(t, from, to))) |>
            mutate(rate = mean(sold), .by = period) |>
            count(period, rate, bin) |>
            mutate(share = n / sum(n), sample = sample, version = version, window = window, .by = period)
        }
        fit_fe(y, design(d, spec, outcome), d$la) |>
          mutate(sample = sample, version = version, spec = spec, window = window, outcome = outcome)
      }) |>
      list_rbind()
  }) |>
  list_rbind()
gain_shares <- list_rbind(gain_shares)
file.remove(data_files)
tick("regressions")

## The bins' estimates with their 95% intervals
estimates <- results |>
  filter(str_starts(term, "bin")) |>
  mutate(
    bin = as.numeric(str_remove(term, "bin")),
    lo = est - qnorm(0.975) * se,
    hi = est + qnorm(0.975) * se
  )

## ---- Console tables ----

cli::cat_line("\n", "Sales, properties, repeat sales and owner-years")
print(counts)

cli::cat_line("\n", "Sample sizes and adjusted previous price coefficient (r), specification A")
results |>
  filter(term == "r", spec == "A") |>
  select(sample, version, window, outcome, n, clusters, params, y_mean, r = est) |>
  print(n = Inf)

cli::cat_line("\n", "Figure 1: the post's against specification A, ", window_labels[["post"]])
estimates |>
  filter(spec == "A", window == "post", between(bin, -2, 12)) |>
  mutate(series = str_c(sample, "_", version)) |>
  select(outcome, bin, series, est) |>
  pivot_wider(names_from = series, values_from = est) |>
  left_join(post_long |> select(outcome, bin, post = est), join_by(outcome, bin)) |>
  mutate(gain = bin_label(bin), .after = bin) |>
  mutate(across(where(is.double) & !bin, \(x) round(x, 2))) |>
  print(n = Inf)

cli::cat_line("\n", "Specifications: mean effect over the loss bins (-25 to -5), gains of 25-55 and gains of 85-125")
estimates |>
  filter(sample == "psqm") |>
  mutate(range = case_when(
    between(bin, -2, -1) ~ "losses",
    between(bin, 3, 5) ~ "gains 25-55",
    between(bin, 9, 12) ~ "gains 85-125"
  )) |>
  filter(!is.na(range)) |>
  summarise(est = round(mean(est), 2), .by = c(outcome, window, version, spec, range)) |>
  pivot_wider(names_from = range, values_from = est) |>
  arrange(outcome, window, version, spec) |>
  print(n = Inf)

## The post's back-of-the-envelope: the change in each bin's share of
## owner-years from 2001-07 to 2008-14 times the bin's selling coefficient,
## summed; and the same for the change from 2008-14 to the last period
contribution <- gain_shares |>
  left_join(
    estimates |>
      filter(outcome == "sell", spec == "A") |>
      select(sample, version, window, bin, coef = est),
    join_by(sample, version, window, bin)
  ) |>
  mutate(coef = coalesce(coef, 0)) |>
  summarise(rate = first(rate), predicted = sum(share * coef), .by = c(sample, version, window, period)) |>
  arrange(sample, version, window, period) |>
  mutate(change = rate - lag(rate), history_dependence = predicted - lag(predicted), .by = c(sample, version, window))
cli::cat_line("\n", "Selling rate (%) by period and the part of its change history dependence explains (pp); the post and the 2018 paper:")
print(post_rates)
contribution |>
  mutate(across(c(rate, predicted, change, history_dependence), \(x) round(x, 2))) |>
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

## Tick labels for the bins' midpoints: break-even, and the grouped tails
label_mid <- function(x) {
  case_when(
    x == 0 ~ "0\n(break-even)",
    x == -30 ~ "<−25",
    x == 200 ~ "≥195",
    .default = str_replace(as.character(x), "-", "−")
  )
}

## The estimates against the midpoint of their bins, a panel for each outcome
## (rows) and optionally each column of facet_cols; break-even, the reference,
## is the open circle at 0
bin_plot <- function(d, colours, bins = -2:12, breaks = 10 * bins, facet_cols = NULL, title = NULL,
                     caption = NULL, dodge = 5, legend_rows = 1) {
  d <- d |>
    filter(between(bin, min(bins), max(bins))) |>
    mutate(
      mid = 10 * bin,
      series = fct(series, levels = names(colours)),
      outcome = fct(unname(outcomes[outcome]), levels = unname(outcomes))
    )
  reference <- distinct(d, outcome, across(any_of(facet_cols))) |> mutate(mid = 0, est = 0)
  ggplot(d, aes(mid, est, colour = series)) +
    geom_hline(yintercept = 0, linewidth = 0.3, colour = "grey50") +
    geom_vline(xintercept = 0, linetype = "dotted", linewidth = 0.4, colour = "grey50") +
    geom_linerange(aes(ymin = lo, ymax = hi), position = position_dodge(width = dodge), linewidth = 0.5) +
    geom_point(position = position_dodge(width = dodge), size = 1.6) +
    geom_point(
      data = reference, aes(mid, est), inherit.aes = FALSE,
      colour = "grey15", shape = 21, fill = "white", size = 2.2
    ) +
    facet_grid(
      rows = vars(outcome),
      cols = if (is.null(facet_cols)) NULL else vars(.data[[facet_cols]]),
      scales = "free_y",
      switch = "y"
    ) +
    scale_colour_manual(values = colours) +
    guides(colour = guide_legend(nrow = legend_rows)) +
    scale_x_continuous(breaks = breaks, labels = label_mid) +
    scale_y_continuous(labels = fmt_1dp) +
    labs(
      x = "Expected gain since purchase, log points (the middle of each bin of 10)",
      y = NULL, colour = NULL, title = title, caption = caption
    ) +
    theme_paper() +
    theme(
      legend.position = "bottom",
      strip.placement = "outside",
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank()
    )
}

## Figure 1: the post's against specification A on the post's years
fig1_colours <- c(
  "Post" = "grey15",
  "All Price Paid sales, price paid" = "#1baf7a",
  "EPC-matched sales, price paid" = "#2a78d6",
  "EPC-matched sales, £/m² incl. stamp duty" = "#eb6834"
)
fig1 <- bind_rows(
  post_long,
  estimates |>
    filter(spec == "A", window == "post") |>
    mutate(series = str_c(samples[sample], ", ", str_to_lower(versions[version])))
)
p1 <- bin_plot(
  fig1,
  fig1_colours,
  title = str_glue("Sale price and chance of selling against a break-even seller, by the owner's expected gain, {window_labels[['post']]}"),
  caption = str_glue(
    "The post's values are read off its Figure 1. Each point compares sellers in the same Local Authority, year and property type, given the previous price and years since purchase.\n",
    "Expected gain: the rise in the Local Authority's repeat-sales index since purchase. Lines: 95% intervals, clustered by Local Authority."
  )
)
save_png(p1, "History dependence Figure 1.png")

## Specifications A and B: the post's controls, and rooms, floor area and
## other factors
## Each specification labelled with its letter, as in the header and console
spec_series <- set_names(str_c(names(specs), ": ", str_remove(specs, "^\\+ ")), names(specs))
spec_colours <- set_names(c("grey55", "#2a78d6", "#1baf7a", "#eb6834", "#6250d6", "grey15"), spec_series)
p2 <- bin_plot(
  estimates |>
    filter(sample == "psqm", window == "post", spec %in% c("A", "B")) |>
    mutate(series = spec_series[spec], version = fct(unname(versions[version]), levels = unname(versions))),
  spec_colours[c("A", "B") |> map_chr(\(x) spec_series[[x]])],
  facet_cols = "version",
  title = str_glue("Adding the EPC's rooms and floor area and other factors to the post's controls, EPC-matched sales, {window_labels[['post']]}"),
  caption = "Other factors: the change in rooms and floor area since purchase (prices), 2021 Output Area Classification group, new build at purchase, leasehold, quarter of purchase (× quarter of sale)."
)
save_png(p2, "History dependence controls.png")

## Specifications B to F: the price-decile tests
p3 <- bin_plot(
  estimates |>
    filter(sample == "psqm", window == "post", spec %in% c("B", "C", "D", "E", "F")) |>
    mutate(series = spec_series[spec], version = fct(unname(versions[version]), levels = unname(versions))),
  spec_colours[c("B", "C", "D", "E", "F") |> map_chr(\(x) spec_series[[x]])],
  facet_cols = "version",
  dodge = 7,
  legend_rows = 3,
  title = str_glue("Taking out the travelling wave: purchase year × sale year effects for each price decile, EPC-matched sales, {window_labels[['post']]}"),
  caption = str_c(
    "Local Authority price decile: of the Local Authorities' mean £/m² incl. stamp duty in 1995–96. ",
    "Price decile within the Local Authority: of the purchase's £/m² incl. stamp duty that year."
  )
)
save_png(p3, "History dependence price deciles.png")

## Beyond the post's data: both windows, specification B, all the bins
p4 <- bin_plot(
  estimates |>
    filter(sample == "psqm", spec == "B") |>
    mutate(
      series = window_labels[window],
      version = fct(unname(versions[version]), levels = unname(versions))
    ),
  set_names(c("grey55", "#2a78d6"), window_labels),
  bins = -3:20,
  breaks = c(-30, seq(0, 200, 20)),
  facet_cols = "version",
  dodge = 4,
  title = "Beyond the post's data: sales to the last full year, EPC-matched sales, with rooms, floor area and other factors (B)",
  caption = "The end bins group losses beyond 25 and gains from 195."
)
save_png(p4, "History dependence beyond the post.png")

## The post's Figure 3: the shares of owner-years by expected gain, before and
## after the crisis and since
period_colours <- set_names(c("grey55", "#eb6834", "#2a78d6"), periods$period)
p5 <- gain_shares |>
  filter(
    (window == "post" & period != periods$period[3]) | (window == "full" & period == periods$period[3]),
    (sample == "ppd") | (version == "psqm")
  ) |>
  mutate(
    panel = fct(
      if_else(sample == "ppd", "All Price Paid sales, price paid", "EPC-matched sales, £/m² incl. stamp duty"),
      levels = c("All Price Paid sales, price paid", "EPC-matched sales, £/m² incl. stamp duty")
    ),
    period = fct(period, levels = periods$period)
  ) |>
  ggplot(aes(10 * bin, 100 * share, fill = period)) +
  geom_col(position = position_dodge(width = 8.5), width = 8) +
  facet_wrap(vars(panel), ncol = 1) +
  scale_fill_manual(values = period_colours) +
  scale_x_continuous(breaks = c(-30, seq(0, 200, 20)), labels = label_mid) +
  labs(
    x = "Expected gain since purchase, log points (the middle of each bin of 10; the end bins group the tails)",
    y = "Share of owner-years (%)",
    fill = NULL,
    title = "Owners' expected gains before the crisis, after it, and since: the post's Figure 3",
    caption = "Owner-years of a 1-in-10 sample of properties. The first two periods use the indices to 2014, as the post; the last, those to the last full year."
  ) +
  theme_paper() +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())
save_png(p5, "History dependence gains.png")
tick("figures")
