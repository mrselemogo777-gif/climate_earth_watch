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
    dekad_date: str = None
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
        if req.dekad_date is None:
            dekad = model_state["builder"].rainfall["date"].max().date()
        else:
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




@app.get("/available-dates")
def get_available_dates():
    """Returns the date range available for scrubbing."""
    builder = model_state["builder"]
    df = builder.rainfall
    return {
        "min_date": df["date"].min().strftime("%Y-%m-%d"),
        "max_date": df["date"].max().strftime("%Y-%m-%d"),
    }



@app.get("/available-dates")
def get_available_dates():
    """Returns the date range available for scrubbing."""
    builder = model_state["builder"]
    df = builder.rainfall
    return {
        "min_date": df["date"].min().strftime("%Y-%m-%d"),
        "max_date": df["date"].max().strftime("%Y-%m-%d"),
    }


@app.get("/districts/summary")
def get_districts_summary(year: int = None, dekad_date: str = None):
    """Returns the current risk tier and probability for all 10 rural districts."""
    districts = [
        "CENTRAL", "CHOBE", "GHANZI", "KGALAGADI", "KGATLENG",
        "KWENENG", "NORTH EAST", "NORTH WEST", "SOUTH EAST", "SOUTHERN"
    ]
    
    results = []
    builder = model_state["builder"]
    predictor = model_state["predictor"]
    risk = model_state["risk"]
    
    # Auto-detect latest dekad if not provided
    if dekad_date is None:
        latest_date = builder.rainfall["date"].max()
        dekad = latest_date.date()
    else:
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
                "probability": round(pred["probability"], 4),
                "dekad_date": str(dekad),
            })
        except Exception as e:
            print(f"Error for {d}: {e}")
            
    return results


@app.get("/historical-ranking")
def get_historical_ranking(top_n: int = 15):
    """
    Run the model across every dekad from 1981 to the latest date,
    aggregate drought probability by year, and return the top-N worst years.
    This is computed by the model, not hardcoded.
    """
    builder = model_state["builder"]
    predictor = model_state["predictor"]
    risk = model_state["risk"]

    # Get all unique dates in the dataset
    df = builder.rainfall
    all_dates = sorted(df["date"].unique())
    districts = [
        "CENTRAL", "CHOBE", "GHANZI", "KGALAGADI", "KGATLENG",
        "KWENENG", "NORTH EAST", "NORTH WEST", "SOUTH EAST", "SOUTHERN"
    ]

    # Group by year: for each year, for each district, find the dekad
    # with the highest drought probability (that's the peak stress dekad)
    year_peaks = {}  # year -> list of (district, dekad_date, probability, tier)

    for date in all_dates:
        dekad = pd.Timestamp(date).date()
        year = dekad.year
        if year not in year_peaks:
            year_peaks[year] = []

        for d in districts:
            try:
                feats = builder.build(d, dekad)
                pred = predictor.predict_proba(feats)
                result = risk.classify(
                    probability=pred["probability"],
                    lag_ratio=feats["lagged_3mo_ratio"],
                    threshold=DEFAULT_THRESHOLD,
                )
                year_peaks[year].append({
                    "district": d,
                    "dekad_date": str(dekad),
                    "probability": round(pred["probability"], 4),
                    "tier": result.tier,
                })
            except Exception:
                continue

    # For each year, count HIGH-tier dekads and compute average probability
    year_summary = []
    for year, records in year_peaks.items():
        high_count = sum(1 for r in records if r["tier"] == "HIGH")
        elevated_count = sum(1 for r in records if r["tier"] == "ELEVATED")
        avg_prob = sum(r["probability"] for r in records) / len(records)
        max_prob = max(r["probability"] for r in records)
        peak = max(records, key=lambda r: r["probability"])

        year_summary.append({
            "year": year,
            "high_dekads": high_count,
            "elevated_dekads": elevated_count,
            "avg_probability": round(avg_prob, 4),
            "max_probability": round(max_prob, 4),
            "peak_district": peak["district"],
            "peak_dekad_date": peak["dekad_date"],
            "peak_tier": peak["tier"],
        })

    # Rank by high_dekads (worst first), then by avg_probability
    year_summary.sort(key=lambda y: (-y["high_dekads"], -y["avg_probability"]))

    return {
        "total_years": len(year_summary),
        "ranking": year_summary[:top_n],
    }
