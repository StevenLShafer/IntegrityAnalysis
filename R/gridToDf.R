# Decode the editable grid's payload into a data.frame.
#
# WHY NOT rhandsontable::hot_to_r() DIRECTLY (2026-12-10). The widget
# sends back the row labels it was DRAWN with (params$rRowHeaders) and
# only the LAST structural change. hot_to_r() reconciles the two for one
# change, so after several rows are deleted (or inserted) in the grid
# itself - right-click, Remove row, more than once - the label count no
# longer matches the data and it stops with "invalid 'row.names'
# length". The error is unhandled inside the Apply Edits observer, so
# Shiny closed the whole session ("Disconnected from the server"): found
# by Steve on the Connect Cloud trial copy after deleting about five
# rows, and production behaves the same. This app never reads the grid's
# row labels (rows are identified by their contents and position), so
# the labels are dropped before decoding and the result is renumbered.
#
# A data.frame passes through untouched: that is the test seam
# shiny::testServer uses in place of the widget's wire format.
.gridToDf <- function(x) {
  if (is.null(x) || is.data.frame(x)) return(x)
  x$params$rRowHeaders <- NULL
  d <- rhandsontable::hot_to_r(x)
  rownames(d) <- NULL
  d
}
