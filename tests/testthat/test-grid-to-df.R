# The grid payload decoder (.gridToDf) survives rows deleted in the grid
# itself. Regression for the 2026-12-10 session crash: rhandsontable's
# hot_to_r() stopped with "invalid 'row.names' length" once several rows
# had been removed with the grid's own menu.

# A payload shaped like the one the widget sends after the user has
# removed rows one at a time: the data has 3 rows left, but the row
# labels are still the 8 the grid was drawn with, and `changes` records
# only the last removal.
gridPayloadAfterDeletes <- function() {
  list(
    data = list(list("Age", 25, 40.1, 5.2),
                list("Weight", 25, 70.3, 9.9),
                list("Height", 25, 170, 8.1)),
    changes = list(event = "afterRemoveRow", ind = 2, ct = 1),
    params = list(
      rClass = "data.frame",
      rColHeaders = list("ROW", "N", "MEAN", "SD"),
      rRowHeaders = as.list(as.character(1:8)),
      rColClasses = list(ROW = "character", N = "numeric",
                         MEAN = "numeric", SD = "numeric")))
}

test_that("hot_to_r itself fails on this payload (documents the cause)", {
  skip_if_not_installed("rhandsontable")
  expect_error(rhandsontable::hot_to_r(gridPayloadAfterDeletes()),
               "row.names")
})

test_that(".gridToDf decodes the grid after several row deletions", {
  skip_if_not_installed("rhandsontable")
  d <- .gridToDf(gridPayloadAfterDeletes())
  expect_s3_class(d, "data.frame")
  expect_identical(nrow(d), 3L)
  expect_identical(names(d), c("ROW", "N", "MEAN", "SD"))
  expect_identical(d$ROW, c("Age", "Weight", "Height"))
  expect_equal(d$MEAN, c(40.1, 70.3, 170))
  expect_identical(rownames(d), c("1", "2", "3"))
})

test_that(".gridToDf passes a data.frame and NULL through unchanged", {
  df <- data.frame(ROW = "Age", N = 25)
  expect_identical(.gridToDf(df), df)
  expect_null(.gridToDf(NULL))
})
