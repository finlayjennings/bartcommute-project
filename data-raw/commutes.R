
devtools::load_all()

# Information about all BART stations
stations <- bart_stations()

# Remove Downtown Berkeley because a trip from DBRK to DBRK is invalid
stations <- stations |>
  dplyr::filter(abbr != "DBRK")

# Commute information for each remaining station
trips <- lapply(stations$abbr, bart_trip) |>
  dplyr::bind_rows()

# Join station information and commute information
commutes <- stations |>
  dplyr::left_join(trips, by = c("abbr" = "orig"))

# Save the dataset in the package
usethis::use_data(commutes, overwrite = TRUE)