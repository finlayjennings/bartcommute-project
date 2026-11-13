# bartcommute
Finlay Jennings

<!--
About this file
&#10;This file renders to README.md, your repo's front page on GitHub. Render it
with the Preview button (or `quarto render project.qmd`), then commit and
push project.qmd, README.md, and man/figures/ (your plots). Change `title`
to your package's name, and leave the rest of the YAML as it is.
&#10;Fill in the five sections below as Part 5 of the assignment describes.
Give each plot's chunk a `fig-cap`: it becomes the plot's alt text.
&#10;The setup chunk loads your package with load_all(), so the README uses
your latest code. Load your other packages there too.
&#10;The README must render without the API: offline, and without a key. Your
analysis uses the data set you stored in Part 3. For anything that calls
the API, and for test() and check(), run it at the console, show the code
with `eval: false`, and paste the output below it in a plain code block:
&#10;
    ::: {.cell}
    &#10;    ```{.r .cell-code}
    your_function("input")
    ```
    :::
&#10;
    ```
    [the output you got at the console]
    ```
&#10;Never put an API key in this file. Comments like this one don't show up
on GitHub.
-->

## Overview

This package, bartcommute, will answer the questions, “Which BART
stations could you live near and still make a 9:00 am class on campus,
and what would the commute cost you each week?” I have used the API from
the BART website with all BART stop information. This package also
includes a ggplot showing the entire map of all bart stations, and the
approximate time it would take to commute from the given station to the
UC Berkeley BART station. The data also includes the amount of transfers
required to make the trip, and what the total fare would be.

## Installation

``` r
install.packages("remotes")
remotes::install_github("finlayjennings/bartcommute")
```

## Usage

\[Your answer here.\]

``` r
bart_stations()

bart_trip("MLBR")

data("commutes", package = "bartcommute")
head(commutes)
```

## Analysis

Some of the stations that differ from standard BART pricing are the SFO
and OAK stops, becuase BART upcharges for airport stations. Depsite
these commutes being similar time lengths as other regular stops, they
are much more expensive. I would live near the Ashby station, the North
Berkeley Station, and the Rockridge station. Ashby and North Berkeley
stations both have the shortest commute times to campus (2 minutes, zero
transfers), and would be very convinient. Both of them have a fare of
\$2.55, so for one week (2.55 x 2 X 5) the total would be \$25.5. I
would also like to live near Rockridge becuase even though it is a bit
farther from campus (12 minute commute with 1 transfer), the fare is
still \$2.55 per ride (\$25.5 per week). Also, there are some of my
favorite restaurants in that area and I like walking around over there.
One limitation of this data is that we cannot see what the neighborhoods
are like from just a map of the stops - maybe a closer station could be
more convinient, but the roads may be busy, or the area does not have
many residential buildings or homes, making it less enjoyable of a place
to reside.

``` r
# Convert station coordinates into geographic points
commutes_sf <- sf::st_as_sf(
  commutes,
  coords = c("lon", "lat"),
  crs = 4326
)
#| label: fig-commute-map
#| fig-cap: "BART station locations colored by commute time to Downtown Berkeley."
# Map stations
ggplot2::ggplot(commutes_sf) +
  ggplot2::geom_sf(ggplot2::aes(color = minutes), size = 3) +
  ggplot2::scale_color_viridis_c(
    name = "Commute time\n(minutes)"
  ) +
  ggplot2::labs(
    title = "BART Commute Times to Downtown Berkeley",
    subtitle = "Trips arriving by 8:45 am on November 18, 2026",
    x = "Longitude",
    y = "Latitude"
  ) +
  ggplot2::theme_minimal()
```

![](man/figures/README-commute-map-1.png)

``` r
#| label: stations-within-30

# Stations with commute times of 30 minutes or less
within_30 <- commutes[
  commutes$minutes <= 30,
  c("name", "city", "minutes", "fare", "transfers")]

within_30 <- within_30[order(within_30$minutes), ]

within_30
```

    # A tibble: 24 × 5
       name                         city       minutes  fare transfers
       <chr>                        <chr>        <dbl> <dbl>     <dbl>
     1 Ashby                        Berkeley         2  2.55         0
     2 North Berkeley               Berkeley         2  2.55         0
     3 El Cerrito Plaza             El Cerrito       5  2.55         0
     4 MacArthur                    Oakland          5  2.55         0
     5 19th St./Oakland             Oakland          9  2.55         0
     6 El Cerrito del Norte         El Cerrito       9  2.55         0
     7 12th St./Oakland City Center Oakland         11  2.55         0
     8 Rockridge                    Oakland         12  2.55         1
     9 Richmond                     Richmond        13  2.55         0
    10 Lake Merritt                 Oakland         14  2.55         0
    # ℹ 14 more rows

``` r
#| label: weekly-cost

commutes <- commutes |>
  dplyr::mutate(
    weekly_cost = fare * 2 * 5
  )

commutes |>
  dplyr::select(name, minutes, fare, weekly_cost, transfers) |>
  dplyr::arrange(weekly_cost)
```

    # A tibble: 49 × 5
       name                         minutes  fare weekly_cost transfers
       <chr>                          <dbl> <dbl>       <dbl>     <dbl>
     1 12th St./Oakland City Center      11  2.55        25.5         0
     2 19th St./Oakland                   9  2.55        25.5         0
     3 Ashby                              2  2.55        25.5         0
     4 El Cerrito del Norte               9  2.55        25.5         0
     5 El Cerrito Plaza                   5  2.55        25.5         0
     6 Lake Merritt                      14  2.55        25.5         0
     7 MacArthur                          5  2.55        25.5         0
     8 North Berkeley                     2  2.55        25.5         0
     9 Richmond                          13  2.55        25.5         0
    10 Rockridge                         12  2.55        25.5         1
    # ℹ 39 more rows

``` r
#| label: commute-cost-plot
#| fig-width: 9
#| fig-height: 6

ggplot2::ggplot(
  commutes,
  ggplot2::aes(
    x = minutes,
    y = weekly_cost,
    color = factor(transfers)
  )
) +
  ggplot2::geom_point(size = 3) +
  ggplot2::labs(
    title = "BART Commute Time vs. Weekly Cost",
    subtitle = "Round trips, five days per week",
    x = "One-way commute time (minutes)",
    y = "Weekly commuting cost (dollars)",
    color = "Number of transfers"
  ) +
  ggplot2::theme_minimal()
```

![](man/figures/README-commute-map-2.png)

``` r
# Find the stations that break the pattern
commutes |>
  dplyr::select(name, minutes, fare, weekly_cost, transfers) |>
  dplyr::arrange(weekly_cost) |>
  print(n = Inf)
```

    # A tibble: 49 × 5
       name                                      minutes  fare weekly_cost transfers
       <chr>                                       <dbl> <dbl>       <dbl>     <dbl>
     1 12th St./Oakland City Center                   11  2.55        25.5         0
     2 19th St./Oakland                                9  2.55        25.5         0
     3 Ashby                                           2  2.55        25.5         0
     4 El Cerrito del Norte                            9  2.55        25.5         0
     5 El Cerrito Plaza                                5  2.55        25.5         0
     6 Lake Merritt                                   14  2.55        25.5         0
     7 MacArthur                                       5  2.55        25.5         0
     8 North Berkeley                                  2  2.55        25.5         0
     9 Richmond                                       13  2.55        25.5         0
    10 Rockridge                                      12  2.55        25.5         1
    11 West Oakland                                   16  2.65        26.5         1
    12 Fruitvale                                      19  3           30           0
    13 Orinda                                         18  3.25        32.5         1
    14 Coliseum                                       22  3.4         34           0
    15 San Leandro                                    26  4.05        40.5         0
    16 Lafayette                                      23  4.1         41           1
    17 Bay Fair                                       30  4.4         44           0
    18 Walnut Creek                                   28  4.6         46           1
    19 Castro Valley                                  39  4.75        47.5         1
    20 Hayward                                        34  4.75        47.5         0
    21 Pleasant Hill/Contra Costa Centre              30  4.8         48           1
    22 South Hayward                                  38  5.15        51.5         0
    23 Civic Center/UN Plaza                          28  5.3         53           1
    24 Embarcadero                                    23  5.3         53           1
    25 Montgomery St.                                 24  5.3         53           1
    26 Powell St.                                     26  5.3         53           1
    27 Concord                                        36  5.35        53.5         1
    28 16th St./Mission                               30  5.45        54.5         1
    29 24th St./Mission                               32  5.5         55           1
    30 North Concord/Martinez                         39  5.6         56           1
    31 Glen Park                                      35  5.7         57           1
    32 Balboa Park                                    37  5.8         58           1
    33 Union City                                     43  5.8         58           0
    34 Colma                                          44  5.95        59.5         1
    35 Daly City                                      41  5.95        59.5         1
    36 West Dublin/Pleasanton                         49  6           60           1
    37 South San Francisco                            48  6.15        61.5         1
    38 Dublin/Pleasanton                              53  6.2         62           1
    39 Fremont                                        47  6.25        62.5         0
    40 Pittsburg/Bay Point                            46  6.3         63           1
    41 Pittsburg Center                               57  6.5         65           1
    42 San Bruno                                      51  6.5         65           1
    43 Warm Springs/South Fremont                     54  6.8         68           0
    44 Millbrae                                       60  6.95        69.5         0
    45 Antioch                                        64  7.35        73.5         1
    46 Milpitas                                       61  7.75        77.5         0
    47 Berryessa/North San Jose                       66  8.1         81           0
    48 Oakland International Airport (OAK)            38 11.4        114.          1
    49 San Francisco International Airport (SFO)      55 12.6        126           1

## Testing

The first test for stations tests that bart_stations returns the correct
columns, which are “abbr”, “name”, “city”, “county”, “lat”, “lon”. The
next test makes sure that bart_stations returns a tibble with 50 rows.
The last test ensures that the station coordinates (lat and lon) are
numeric.

My first test for trip shows that bart_trip returns the correct columns
and shape. The next test ensures that bart_trip follows basic trip
rules, such as the trip and the fares are not equal to 0 and are
numeric, the date is in the correct format of mdy_hm in LA timezone.
Also, that all of the trips arrive before the deadline of 8:45 am. My
next test makes sure that bart_trip handles trips with transfers = 0,
and the next test makes sure it handles trips that have one or more
transfers. The next test tests that bart_trip gives an error for invalid
origins, as in station abbreviations that do not exist in the database.
The final test ensures that bart_trip rejects trips from a station to
itself, which would be an invalid trip.

``` r
# This code was recieved by running devtools::test()
# ℹ Testing bartcommute
# ✔ | F W  S  OK | Context
# ✔ |          7 stations                                                                                                                       
# ✔ |         11 | trip [2.0s]                                                                                                                    

# ══ Results ═════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# Duration: 2.9 s

# [ FAIL 0 | WARN 0 | SKIP 0 | PASS 18 ]

# This code was recieved by running devtools::check()

# ── R CMD check results ────────────────────────────────────────────────────────────────────────────────────────────────── bartcommute 0.1.0 ────
# Duration: 22.7s

# 0 errors ✔ | 0 warnings ✔ | 0 notes ✔
```
