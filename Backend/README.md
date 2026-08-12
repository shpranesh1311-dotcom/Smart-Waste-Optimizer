# Smart Waste Collection Optimizer API

This backend is built using R `plumber` and serves as a REST API for the Smart Waste frontend. It exclusively loads pre-trained machine learning models (`.rds`) and connects to the `Dataset` and `Results` directories to prevent retraining while serving analytical data.

## 📂 Folder Structure

- **`plumber.R`**: Main routing file where all endpoints are defined.
- **`start_server.R`**: Initialization script to launch the server.
- **`model_loader.R`**: Safely loads the `.rds` files into the global environment on startup.
- **`api_config.R`**: Configures CORS (Cross-Origin Resource Sharing) and global exception handlers.
- **`helper_functions.R`**: Standardizes API responses to JSON.
- **`*_service.R`**: Modular services to compute/aggregate logic for predictions, dashboard, and stats.

## 📦 Required R Packages

The script automatically ensures these are installed:
- `plumber` (for REST API)
- `jsonlite` (for JSON parsing)
- `dplyr` (for data manipulation)
- `caret` (for model dependencies)
- `randomForest` (for loading the RF model)
- `gbm` (for gradient boosting dependencies)

## 🚀 How to Start the Server

1. Open RStudio.
2. Ensure your working directory is set to `SmartWasteOptimizer`.
3. Open `Backend/start_server.R` and click **Source** (or run `Rscript Backend/start_server.R` from terminal).
4. The server will start on `http://127.0.0.1:8000`. You will see Swagger UI if you navigate there in a browser.

## 🌐 API Endpoints

### 1. `GET /api/health`
Check if the server is alive.
**Response**:
```json
{
  "status": "success",
  "message": "Success",
  "data": {
    "status": "UP",
    "message": "Backend is running and healthy."
  }
}
```

### 2. `POST /api/predict`
Takes in Area details and returns waste/collection predictions from the `.rds` model.
**Request Body (JSON)**:
```json
{
  "population": 45000,
  "shops": 500,
  "temperature": 32.5,
  "rainfall": 0,
  "holiday": "No",
  "festival": "No",
  "traffic": "Moderate"
}
```
**Response**:
```json
{
  "status": "success",
  "message": "Success",
  "data": {
    "predicted_waste_generated": 5200,
    "collection_required": "Yes",
    "confidence": 95.5,
    "recommendation": "Deploy collection truck immediately."
  }
}
```

### 3. `GET /api/dashboard`
Returns KPIs for the main dashboard (Areas, Waste today, overflow counts).

### 4. `GET /api/areas`
Returns metrics grouped by Area ID.

### 5. `GET /api/bins`
Returns fill status and warnings for bins in all areas.

## 🛠 Troubleshooting

- **"Model file not found"**: Ensure `Models/Random_Forest.rds` exists.
- **CORS Errors**: The `api_config.R` handles this. Make sure you don't run the frontend on a strictly locked-down HTTPS domain trying to hit HTTP localhost without mixed-content exceptions.
