
#' Information about BART stations
#'
#' @param key BART API key
#'
#' @returns A data frame with each BART station's abbreviation,
#' name, city, county, latitude, and longitude
#'
#' @examples
#' bart_stations()
#'
#' @export

bart_stations <- function(key = Sys.getenv("BART_KEY")) {

  request <- httr2::request("https://api.bart.gov/api/stn.aspx") |>
    httr2::req_url_query(
      cmd = "stns",
      key = key,
      json = "y"
    )

  response <- httr2::req_perform(request)

  result <- httr2::resp_body_json(response)

  stations <- result$root$stations$station

  tibble::tibble(
    abbr = sapply(stations, function(x) x[["abbr"]]),
    name = sapply(stations, function(x) x[["name"]]),
    city = sapply(stations, function(x) x[["city"]]),
    county = sapply(stations, function(x) x[["county"]]),
    lat = as.numeric(sapply(stations, function(x) x[["gtfs_latitude"]])),
    lon = as.numeric(sapply(stations, function(x) x[["gtfs_longitude"]]))
  )
}

