#' BART Commute Data
#'
#' Information about BART stations and their commute times
#' to Downtown Berkeley, using trips arriving by 8:45 am.
#'
#' @format A data frame with 49 rows and 12 columns:
#' \describe{
#'   \item{abbr}{Station abbreviation}
#'   \item{name}{Station name}
#'   \item{city}{City where the station is located}
#'   \item{county}{County where the station is located}
#'   \item{lat}{Station latitude, in decimal degrees}
#'   \item{lon}{Station longitude, in decimal degrees}
#'   \item{dest}{Destination station abbreviation}
#'   \item{depart}{Trip departure date and time}
#'   \item{arrive}{Trip arrival date and time}
#'   \item{minutes}{Trip duration, in minutes}
#'   \item{fare}{One-way fare, in US dollars}
#'   \item{transfers}{Number of transfers}
#' }
#' @source BART API, https://api.bart.gov/api/
#' Data retrieved November 12, 2026.
"commutes"