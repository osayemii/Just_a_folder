"""Shared Netflix data loading and preprocessing.

The original CSV is never modified. Cleaned Movie and TV Show files are
written to outputs/ so each recommender uses the same prepared data.
"""
from pathlib import Path
import pandas as pd
from config import DATA_PATH, OUTPUT_DIR

REQUIRED_COLUMNS = ["show_id", "type", "title", "cast", "country", "rating", "listed_in"]
VALID_TYPES = {"Movie", "TV Show"}


def load_and_prepare(path=DATA_PATH, drop_required_nulls=True):
    """Load, validate, clean and split the Netflix catalogue."""
    path = Path(path)
    if not path.is_file():
        raise FileNotFoundError(f"Netflix dataset was not found: {path}")

    df = pd.read_csv(path)
    if df.empty:
        raise ValueError("The Netflix dataset contains no rows.")

    df.columns = [str(column).strip().lower() for column in df.columns]
    missing_columns = sorted(set(REQUIRED_COLUMNS) - set(df.columns))
    if missing_columns:
        raise ValueError(f"Dataset is missing required columns: {missing_columns}")

    # Remove duplicate non-empty IDs. Blank IDs are retained because they do
    # not identify records reliably enough to deduplicate them.
    df["show_id"] = df["show_id"].fillna("").astype(str).str.strip()
    has_id = df["show_id"] != ""
    identified = df.loc[has_id].drop_duplicates(subset=["show_id"], keep="first")
    unidentified = df.loc[~has_id]
    df = pd.concat([identified, unidentified], ignore_index=True)

    for column in df.select_dtypes(include="object").columns:
        df[column] = df[column].fillna("").astype(str).str.strip()

    df["type"] = df["type"].str.strip()
    df = df[df["type"].isin(VALID_TYPES)].copy()
    if df.empty:
        raise ValueError("No rows with type 'Movie' or 'TV Show' were found.")

    # Aptech's specified cleaning rule: remove records missing cast,
    # country or Netflix content-classification rating.
    if drop_required_nulls:
        required = ["cast", "country", "rating"]
        before = len(df)
        df = df[(df[required] != "").all(axis=1)].copy()
        print(f"Rows removed for missing cast/country/rating: {before - len(df)}")

    if df.empty:
        raise ValueError("No titles remain after preprocessing. Check the missing-value rule.")

    for column in ["listed_in", "cast", "director"]:
        if column in df.columns:
            df[column] = df[column].str.replace(r"\s*,\s*", ", ", regex=True)

    movies = df[df["type"] == "Movie"].reset_index(drop=True)
    shows = df[df["type"] == "TV Show"].reset_index(drop=True)

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    movies.to_csv(OUTPUT_DIR / "movies_clean.csv", index=False)
    shows.to_csv(OUTPUT_DIR / "tv_shows_clean.csv", index=False)
    print(f"Prepared {len(df)} titles: {len(movies)} movies, {len(shows)} TV shows.")
    return df.reset_index(drop=True), movies, shows


def build_metadata_text(frame):
    """Build a consistent, field-labelled text document for each title."""
    fields = ["title", "cast", "director", "country", "rating", "listed_in", "description"]

    def make_document(row):
        parts = []
        for field in fields:
            value = str(row.get(field, "")).strip()
            if value and value.lower() != "nan":
                parts.append(f"{field.replace('_', ' ')}: {value}")
        return " ".join(parts)

    return frame.apply(make_document, axis=1)

