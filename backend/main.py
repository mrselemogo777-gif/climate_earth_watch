from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from typing import List
from datetime import datetime, timezone
from contextlib import asynccontextmanager
import pandas as pd
import joblib

from services.predictor import DroughtPredictor
from services.feature_builder import FeatureBuilder
from services.risk import RiskClassifier
from utils.config import RAIN_CSV, FEATURES_PKL, DEFAULT_THRESHOLD, DEFAULT_LAG_MAX

# Global state
model_state = {}

@asynccontextmanager
async def lifespan(app: FastAPI):
    print("Loading Pula Watch models and rainfall data...")
    predictor = DroughtPredictor().load()
    rainfall = pd.read_csv(RAIN_CSV)
    rainfall["date"] = pd.to_datetime(rainfall["date"])
    features = joblib.load(FEATURES_PKL)
    
    model_state["predictor"] = predictor
    model_state["builder"] = FeatureBuilder(rainfall, features)
    model_state["risk"] = RiskClassifier(lag_max=DEFAULT_LAG_MAX)
    print("✅ Models ready.")
    yield
    model_state.clear()

app = FastAPI(title="Earth Watch API", lifespan=lifespan)
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])

class ClassifyRequest(BaseModel):
    district: str
    year: int
    dekad_date: str = Field(..., description="YYYY-MM-DD format")
    threshold: float = DEFAULT_THRESHOLD

class FeatureValue(BaseModel):
    name: str
    group: str
    value: float
    is_primary: bool

class ClassifyResponse(BaseModel):
    district: str
    year: int
    tier: str
    probability: float
    rf_prob: float
    xgb_prob: float
    lagged_3mo_ratio: float
    threshold_used: float
    rule_fires: bool
    features: List[FeatureValue]
    generated_at: str

# Feature groups for UI
GROUPS = {
    'Current dekad': ['rfh', 'rfh_avg', 'r1h', 'r1h_avg', 'rfq', 'r1q', 'month', 'is_wet'],
    'Lagged 3-month rainfall': ['r3h_lag1', 'r3h_lag2', 'r3h_lag3', 'r3h_lag4', 'r3h_lag5', 'r3h_lag6'],
    'Lagged 3-month ratio': ['r3h_lag1_ratio', 'r3h_lag2_ratio', 'r3h_lag3_ratio', 'r3h_lag4_ratio', 'r3h_lag5_ratio', 'r3h_lag6_ratio'],
    'Lagged 1-month': ['r1h_lag1', 'r1h_lag2', 'r1h_lag3'],
    'Spatial context': ['neighbour_lag1_ratio', 'neighbour_lag2_ratio'],
    'Cumulative deficit': ['lagged_3mo_avg', 'lagged_3mo_ratio', 'recent_deficit_count'],
    'Climate index': ['enso_oni'],
    'Derived': ['rfh_ratio', 'r1h_ratio'],
}
PRIMARY = {'r3h_lag1_ratio', 'r3h_lag2_ratio', 'r3h_lag3_ratio', 'r3h_lag4_ratio', 'r3h_lag5_ratio', 'r3h_lag6_ratio', 'lagged_3mo_ratio'}

@app.get("/health")
def health():
    return {"status": "ok"}

@app.post("/classify", response_model=ClassifyResponse)
def classify(req: ClassifyRequest):
    try:
        dekad = pd.to_datetime(req.dekad_date).date()
        builder = model_state["builder"]
        predictor = model_state["predictor"]
        risk = model_state["risk"]

        # 1. Build features
        feats = builder.build(req.district.upper(), dekad)
        
        # 2. Run real ensemble
        pred = predictor.predict_proba(feats)
        
        # 3. Apply real risk logic
        result = risk.classify(
            probability=pred["probability"],
            lag_ratio=feats["lagged_3mo_ratio"],
            threshold=req.threshold
        )

        # 4. Format for UI
        features_out = []
        for group, names in GROUPS.items():
            for name in names:
                features_out.append(FeatureValue(
                    name=name, group=group, value=float(feats.get(name, 0.0)), is_primary=(name in PRIMARY)
                ))

        return ClassifyResponse(
            district=req.district.upper(),
            year=req.year,
            tier=result.tier,
            probability=round(pred["probability"], 4),
            rf_prob=round(pred["rf_prob"], 4),
            xgb_prob=round(pred["xgb_prob"], 4),
            lagged_3mo_ratio=round(feats["lagged_3mo_ratio"], 4),
            threshold_used=req.threshold,
            rule_fires=result.rule_fires,
            features=features_out,
            generated_at=datetime.now(timezone.utc).isoformat(),
        )
    except ValueError as e:
        raise HTTPException(400, str(e))
    except Exception as e:
        raise HTTPException(500, str(e))



@app.get("/districts/summary")
def get_districts_summary(year: int = 2015, dekad_date: str = "2015-11-01"):
    """Returns the current risk tier and probability for all 10 rural districts."""
    districts = [
        "CENTRAL", "CHOBE", "GHANZI", "KGALAGADI", "KGATLENG",
        "KWENENG", "NORTH EAST", "NORTH WEST", "SOUTH EAST", "SOUTHERN"
    ]
    
    results = []
    builder = model_state["builder"]
    predictor = model_state["predictor"]
    risk = model_state["risk"]
    dekad = pd.to_datetime(dekad_date).date()
    
    for d in districts:
        try:
            feats = builder.build(d, dekad)
            pred = predictor.predict_proba(feats)
            result = risk.classify(
                probability=pred["probability"],
                lag_ratio=feats["lagged_3mo_ratio"],
                threshold=DEFAULT_THRESHOLD
            )
            results.append({
                "district_id": d.lower().replace(" ", "_"),
                "district_name": d.title(),
                "tier": result.tier,
                "probability": round(pred["probability"], 4)
            })
        except Exception as e:
            print(f"Error for {d}: {e}")
            
    return results
