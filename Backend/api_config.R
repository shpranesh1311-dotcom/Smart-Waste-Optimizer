# =====================================================================
# Script: api_config.R
# Description: Configures CORS and global error handling for Plumber.
# =====================================================================

source("Backend/helper_functions.R")

#* @filter cors
function(req, res){

  res$setHeader("Access-Control-Allow-Origin", "*")
  res$setHeader("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
  res$setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization")

  if (req$REQUEST_METHOD == "OPTIONS") {
    res$status <- 200
    return(list())
  }

  plumber::forward()
}

#* @error
function(req, res, err){
  res$status <- 500
  return(error_response("Internal Server Error", err$message))
}