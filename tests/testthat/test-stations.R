test_that("bart_stations returns the correct columns", {
  stations <- bart_stations()

  expect_named(
    stations,
    c("abbr", "name", "city", "county", "lat", "lon")
  )

  expect_true(is.numeric(stations$lat))
  expect_true(is.numeric(stations$lon))
})

test_that("bart_stations returns a tibble with 50 rows", {
  stations <- bart_stations()

  expect_s3_class(stations, "tbl_df")
  expect_equal(nrow(stations), 50)
})

test_that("station coordinates are numeric", {
  stations <- bart_stations()

  expect_type(stations$lat, "double")
  expect_type(stations$lon, "double")
})