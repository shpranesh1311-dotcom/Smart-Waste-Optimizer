# =====================================================================
# Script: 06_model_comparison.R
# Description: Compares trained models, identifies the best performers,
#              and extracts feature importance.
# =====================================================================

cat("Starting Model Comparison...\n")

source("R_Code/utils.R")
ensure_packages(c("ggplot2", "caret", "randomForest", "gbm"))

class_metrics <- read.csv("Results/classification_metrics.csv")
reg_metrics <- read.csv("Results/regression_metrics.csv")

cat("\n--- Classification Model Comparison ---\n")
print(class_metrics)

cat("\n--- Regression Model Comparison ---\n")
print(reg_metrics)

# Best Classification Model (Based on AUC, then F1)
best_class <- class_metrics[order(-class_metrics$AUC, -class_metrics$F1_Score), ][1,]
cat(sprintf("\n*** BEST CLASSIFICATION MODEL ***\n%s with AUC: %s\n", best_class$Model, best_class$AUC))

# Best Regression Model (Based on RMSE)
best_reg <- reg_metrics[order(reg_metrics$RMSE), ][1,]
cat(sprintf("\n*** BEST REGRESSION MODEL ***\n%s with RMSE: %s\n", best_reg$Model, best_reg$RMSE))

# Bar charts for comparison
p1 <- ggplot(class_metrics, aes(x = reorder(Model, AUC), y = AUC, fill = Model)) +
  geom_bar(stat = "identity") +
  coord_flip() +
  labs(title = "Classification Models AUC Comparison", x = "Model", y = "AUC") +
  theme_smart_waste() + theme(legend.position = "none")
ggsave("Graphs/Model_Comparison_Classification.png", p1, width = 8, height = 6)

p2 <- ggplot(reg_metrics, aes(x = reorder(Model, -RMSE), y = RMSE, fill = Model)) +
  geom_bar(stat = "identity") +
  coord_flip() +
  labs(title = "Regression Models RMSE Comparison", x = "Model", y = "RMSE (Lower is Better)") +
  theme_smart_waste() + theme(legend.position = "none")
ggsave("Graphs/Model_Comparison_Regression.png", p2, width = 8, height = 6)

# Feature Importance for Random Forest (Classification)
rf_model <- readRDS("Models/Random_Forest.rds")
importance_df <- varImp(rf_model, scale = FALSE)$importance
importance_df$Feature <- rownames(importance_df)

p3 <- ggplot(importance_df, aes(x = reorder(Feature, Overall), y = Overall)) +
  geom_bar(stat = "identity", fill = "steelblue") +
  coord_flip() +
  labs(title = "Feature Importance (Random Forest Classifier)", x = "Feature", y = "Importance") +
  theme_smart_waste()
ggsave("Graphs/Feature_Importance_RF_Class.png", p3, width = 8, height = 8)

cat("\nModel Comparison and Feature Importance extraction completed.\n\n")
