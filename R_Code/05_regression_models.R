# =====================================================================
# Script: 05_regression_models.R
# Description: Trains and evaluates regression models for
#              predicting Waste_Generated_kg.
# =====================================================================

cat("Starting Regression Models Training...\n")

source("R_Code/utils.R")
ensure_packages(c("caret", "randomForest", "gbm"))

df <- read.csv("Dataset/engineered_waste_dataset.csv", stringsAsFactors = TRUE)

# Remove the classification target to avoid data leakage in predicting waste amount
df_reg <- df
df_reg$Collection_Required <- NULL

# Split Dataset (80% Train, 20% Test)
set.seed(123)
trainIndex <- createDataPartition(df_reg$Waste_Generated_kg, p = .8, list = FALSE, times = 1)
dfTrain <- df_reg[ trainIndex,]
dfTest  <- df_reg[-trainIndex,]

fitControl <- trainControl(method = "cv", number = 5)

reg_models <- list()
metrics_list <- list()

cat("1. Training Linear Regression...\n")
set.seed(123)
lm_model <- train(Waste_Generated_kg ~ ., data = dfTrain, method = "lm", trControl = fitControl)
reg_models[["Linear_Regression"]] <- lm_model

cat("2. Training Random Forest Regressor...\n")
set.seed(123)
rf_model <- train(Waste_Generated_kg ~ ., data = dfTrain, method = "rf", trControl = fitControl, ntree = 100)
reg_models[["Random_Forest_Regressor"]] <- rf_model

cat("3. Training Gradient Boosting Regressor...\n")
set.seed(123)
gbm_model <- train(Waste_Generated_kg ~ ., data = dfTrain, method = "gbm", trControl = fitControl, verbose = FALSE)
reg_models[["Gradient_Boosting_Regressor"]] <- gbm_model

# Evaluate on Test Set
for(name in names(reg_models)) {
  model <- reg_models[[name]]
  
  preds <- predict(model, newdata = dfTest)
  actuals <- dfTest$Waste_Generated_kg
  
  # Metrics
  rmse_val <- RMSE(preds, actuals)
  mae_val <- MAE(preds, actuals)
  r2_val <- R2(preds, actuals)
  
  metrics_list[[name]] <- data.frame(
    Model = name,
    RMSE = round(rmse_val, 4),
    MAE = round(mae_val, 4),
    R_Squared = round(r2_val, 4)
  )
  
  # Predicted vs Actual Plot
  png(paste0("Graphs/", name, "_Pred_vs_Actual.png"), width = 800, height = 600)
  plot(actuals, preds, main = paste("Predicted vs Actual:", name),
       xlab = "Actual Waste (kg)", ylab = "Predicted Waste (kg)", col = "darkblue", pch = 16)
  abline(0, 1, col = "red", lwd = 2)
  dev.off()
  
  # Residual Plot
  residuals <- actuals - preds
  png(paste0("Graphs/", name, "_Residuals.png"), width = 800, height = 600)
  plot(preds, residuals, main = paste("Residuals:", name),
       xlab = "Predicted Waste (kg)", ylab = "Residuals", col = "darkgreen", pch = 16)
  abline(h = 0, col = "red", lwd = 2)
  dev.off()
  
  # Save Model
  saveRDS(model, paste0("Models/", name, ".rds"))
}

# Combine Metrics and Save
reg_metrics_df <- do.call(rbind, metrics_list)
write.csv(reg_metrics_df, "Results/regression_metrics.csv", row.names = FALSE)

cat("Regression Models Training Completed. Models saved in 'Models/' and metrics in 'Results/'.\n\n")
