# =====================================================================
# Script: install_packages.R
# Description: Installs required R packages for the Plumber Backend API.
# =====================================================================

required_packages <- c("plumber", "jsonlite", "dplyr", "caret", "randomForest", "gbm")

for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    cat(sprintf("Installing package: %s\n", pkg))
    install.packages(pkg, repos = "http://cran.us.r-project.org")
  } else {
    cat(sprintf("Package '%s' is already installed.\n", pkg))
  }
}

cat("All required packages are installed.\n")
