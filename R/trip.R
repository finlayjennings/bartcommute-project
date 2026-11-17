
#' Find a BART trip between two stations
#'
#' @param orig The abbreviation of the starting station
#' @param dest The abbreviation of the destination station
#' @param arrive_by The time the trip must arrive by
#' @param date The date of the trip
#' @param key BART API key
#'
#' @returns A data frame with the origin, destination, departure time,
#' arrival time, trip duration, Clipper fare, and number of transfers
#'
#' @examples
#' bart_trip("MLBR")
#'
#' @export

bart_trip <- function(orig, dest = "DBRK", arrive_by = "8:45am",
                      date = "11/18/2026", key = Sys.getenv("BART_KEY")) {
    if (!is.character(orig) || length(orig) != 1 || is.na(orig)) {
    stop("orig must be a single character string.", call. = FALSE)
  }
    if (orig == dest) {
    stop(
      "Origin and destination must be different stations.",
      call. = FALSE
    )
  }
  request <- httr2::request("https://api.bart.gov/api/sched.aspx") |>
    httr2::req_url_query(
      cmd = "arrive",
      orig = orig,
      dest = dest,
      date = date,
      time = arrive_by,
      b = 0,
      a = 0,
      key = key,
      json = "y"
    )

  response <- httr2::req_perform(request)

  result <- httr2::resp_body_json(response)

  trip <- result$root$schedule$request$trip

  tibble::tibble(
    orig = trip[["@origin"]],
    dest = trip[["@destination"]],
    depart = lubridate::mdy_hm(
      paste(trip[["@origTimeDate"]], trip[["@origTimeMin"]]),
      tz = "America/Los_Angeles"
    ),
    arrive = lubridate::mdy_hm(
      paste(trip[["@destTimeDate"]], trip[["@destTimeMin"]]),
      tz = "America/Los_Angeles"
    ),
    minutes = as.numeric(trip[["@tripTime"]]),
    fare = as.numeric(
  Filter(
    function(x) x[["@class"]] == "clipper",
    trip$fares$fare
  )[[1]][["@amount"]]
),
    transfers = length(trip$leg) - 1
  )
}
