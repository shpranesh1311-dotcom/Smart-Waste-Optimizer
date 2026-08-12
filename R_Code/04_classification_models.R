# =====================================================================
# Script: 04_classification_models.R
# Description: Trains and evaluates classification models for
#              predicting Collection_Required.
# =====================================================================

cat("Starting Classification Models Training...\n")

source("R_Code/utils.R")
ensure_packages(c("caret", "rpart", "randomForest", "gbm", "pROC"))

df <- read.csv("Dataset/engineered_waste_dataset.csv", stringsAsFactors = TRUE)

# Ensure Target is Factor
df$Collection_Required <- as.factor(df$Collection_Required)

# Split Dataset (80% Train, 20% Test)
set.seed(123) # Fixed random seed
trainIndex <- createDataPartition(df$Collection_Required, p = .8, list = FALSE, times = 1)
dfTrain <- df[ trainIndex,]
dfTest  <- df[-trainIndex,]

# Standardize controls for cross-validation
fitControl <- trainControl(method = "cv", number = 5, classProbs = TRUE, summaryFunction = twoClassSummary)

models_list <- list()
metrics_list <- list()

cat("1. Training Logistic Regression...\n")
set.seed(123)
log_reg <- train(Collection_Required ~ ., data = dfTrain, method = "glm", family = "binomial", metric = "ROC", trControl = fitControl)
models_list[["Logistic_Regression"]] <- log_reg

cat("2. Training Decision Tree...\n")
set.seed(123)
dtree <- train(Collection_Required ~ ., data = dfTrain, method = "rpart", metric = "ROC", trControl = fitControl)
models_list[["Decision_Tree"]] <- dtree

cat("3. Training Random Forest...\n")
set.seed(123)
rf <- train(Collection_Required ~ ., data = dfTrain, method = "rf", metric = "ROC", trControl = fitControl, ntree = 100)
models_list[["Random_Forest"]] <- rf

cat("4. Training Gradient Boosting...\n")
set.seed(123)
gbm_model <- train(Collection_Required ~ ., data = dfTrain, method = "gbm", metric = "ROC", trControl = fitControl, verbose = FALSE)
models_list[["Gradient_Boosting"]] <- gbm_model

# Evaluate on Test Set
png("Graphs/ROC_Curves_Classification.png", width = 800, height = 800)
colors <- c("black", "red", "blue", "green")
i <- 1
for(name in names(models_list)) {
  model <- models_list[[name]]
  
  # Predictions
  preds_class <- predict(model, newdata = dfTest)
  preds_prob <- predict(model, newdata = dfTest, type = "prob")
  
  # Confusion Matrix
  cm <- confusionMatrix(preds_class, dfTest$Collection_Required, positive = "Yes")
  
  # Extract Metrics
  acc <- cm$overall['Accuracy']
  precision <- cm$byClass['Pos Pred Value']
  recall <- cm$byClass['Sensitivity']
  f1 <- cm$byClass['F1']
  
  # ROC and AUC
  roc_obj <- roc(dfTest$Collection_Required, preds_prob$Yes, levels = c("No", "Yes"))
  auc_val <- auc(roc_obj)
  
  # Plot ROC
  if (i == 1) {
    plot(roc_obj, col = colors[i], main = "ROC Curves for Classification Models")
  } else {
    lines(roc_obj, col = colors[i])
  }
  
  metrics_list[[name]] <- data.frame(
    Model = name,
    Accuracy = round(acc, 4),
    Precision = round(precision, 4),
    Recall = round(recall, 4),
    F1_Score = round(f1, 4),
    AUC = round(auc_val, 4)
  )
  
  # Save model
  saveRDS(model, paste0("Models/", name, ".rds"))
  i <- i + 1
}

legend("bottomright", legend = names(models_list), col = colors, lwd = 2)
dev.off()

# Combine Metrics and Save
class_metrics_df <- do.call(rbind, metrics_list)
write.csv(class_metrics_df, "Results/classification_metrics.csv", row.names = FALSE)

cat("Classification Models Training Completed. Models saved in 'Models/' and metrics in 'Results/'.\n\n")
