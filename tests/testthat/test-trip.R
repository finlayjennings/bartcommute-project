test_that("bart_trip returns the correct columns and shape", {
  trip <- bart_trip("MLBR")

  expect_named(
    trip,
    c("orig", "dest", "depart", "arrive",
      "minutes", "fare", "transfers")
  )

  expect_equal(nrow(trip), 1)
})


test_that("bart_trip follows basic trip rules", {
  trip <- bart_trip("MLBR")

  expect_true(all(trip$minutes > 0))
  expect_true(all(trip$fare > 0))

  expect_equal(
    trip$minutes,
    as.numeric(difftime(
      trip$arrive,
      trip$depart,
      units = "mins"
    ))
  )

  deadline <- lubridate::mdy_hm(
    "11/18/2026 8:45am",
    tz = "America/Los_Angeles"
  )

  expect_true(all(trip$arrive <= deadline))
})

test_that("bart_trip handles trips with no transfers", {
  trip <- bart_trip("MLBR")

  expect_equal(trip$transfers, 0)
})

test_that("bart_trip handles trips with transfers", {
  trip <- bart_trip("DUBL")

  expect_true(trip$transfers > 0)
})

test_that("bart_trip gives an error for invalid origins", {
  expect_error(
    bart_trip(c("MLBR", "DUBL")),
    "orig.*single character string"
  )

  expect_error(
    bart_trip("XXXX")
  )
})

test_that("bart_trip rejects trips from a station to itself", {
  expect_error(
    bart_trip("DBRK"),
    "Origin and destination must be different stations"
  )
})