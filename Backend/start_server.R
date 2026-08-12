# =====================================================================
# Script: start_server.R
# Description: Starts the Plumber API server on port 8000.
# =====================================================================

# Ensure dependencies
#source("Backend/install_packages.R")

library(plumber)

cat("\n=======================================================\n")
cat(" STARTING SMART WASTE API SERVER\n")
cat("=======================================================\n\n")

# Provide an absolute or relative path to the plumber.R script
pr <- plumb("Backend/plumber.R")

# Run the server
# Host 0.0.0.0 allows external connections (like the frontend)
pr$run(host = "0.0.0.0", port = 8000, swagger = TRUE)
