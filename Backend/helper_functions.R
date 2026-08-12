# =====================================================================
# Script: helper_functions.R
# Description: Utility functions for consistent API responses.
# =====================================================================

# Standard success response
success_response <- function(data, message = "Success") {
  list(
    status = "success",
    message = message,
    data = data
  )
}

# Standard error response
error_response <- function(message, details = NULL) {
  list(
    status = "error",
    message = message,
    details = details
  )
}
