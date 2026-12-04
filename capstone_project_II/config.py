from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA_PATH = ROOT / "netflix_titles.csv"
OUTPUT_DIR = ROOT / "outputs"
CACHE_DIR = ROOT / "cache"
RANDOM_STATE = 42
TOP_K = 5

# The Aptech workflow separates Movies and TV Shows. Directors are used
# for Movies; the original feature specification omits them for TV Shows.
COMMON_FEATURES = ["cast", "country", "listed_in", "rating"]
MOVIE_FEATURES = COMMON_FEATURES + ["director"]
TEXT_FEATURES = ["title", "cast", "director", "country", "rating", "listed_in", "description"]
