# =====================================================================
# Script: utils.R
# Description: Utility functions for checking and installing packages,
#              and standardizing themes for plotting.
# =====================================================================

# Function to safely check, install and load packages
ensure_packages <- function(packages) {
  for (pkg in packages) {
    if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
      cat(sprintf("Package '%s' is missing. Installing...\n", pkg))
      install.packages(pkg, repos = "http://cran.us.r-project.org")
      library(pkg, character.only = TRUE)
    }
  }
}

# Ensure all necessary output directories exist
setup_directories <- function() {
  dirs <- c("Graphs", "Models", "Results", "Dataset")
  for (d in dirs) {
    if (!dir.exists(d)) {
      dir.create(d)
      cat(sprintf("Created directory: %s\n", d))
    }
  }
}

# Custom professional theme for ggplot2
# Requires ggplot2 to be loaded first
theme_smart_waste <- function() {
  theme_minimal() +
    theme(
      plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
      plot.subtitle = element_text(size = 12, hjust = 0.5, color = "gray40"),
      axis.title = element_text(face = "bold", size = 11),
      axis.text = element_text(size = 10),
      legend.position = "bottom",
      panel.grid.minor = element_blank()
    )
}
