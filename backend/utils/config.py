"""Earth Watch config — points directly at Pula Watch assets."""
from pathlib import Path

# Point to the existing Pula Watch installation
PULA_BASE = Path.home() / "pula-watch"
MODELS_DIR = PULA_BASE / "models"
UTILS_DIR = PULA_BASE / "utils"

RAIN_CSV = UTILS_DIR / "bwa-rainfall-engineered.csv"
ENSEMBLE_PKL = MODELS_DIR / "drought_ensemble.pkl"
FEATURES_PKL = MODELS_DIR / "features.pkl"

DEFAULT_THRESHOLD = 0.65
DEFAULT_LAG_MAX   = 0.72
RISK_HIGH     = 0.80
RISK_ELEVATED = 0.65
ENSEMBLE_WEIGHTS = {"random_forest": 0.5, "xgboost": 0.5}
