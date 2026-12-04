# Sentence-BERT Recommender
# A pretrained Sentence-BERT model converts metadata into semantic embeddings.
# We are using a pretrained model; we are not training BERT from scratch.

import numpy as np
from sklearn.metrics.pairwise import cosine_similarity
from data_preprocessing import build_metadata_text
from config import TOP_K, CACHE_DIR

MODEL_NAME = "sentence-transformers/all-MiniLM-L6-v2"


# STEP 1: Prepare Sentence-BERT embeddings
def prepare_bert_data(movies, shows):

    try:
        from sentence_transformers import SentenceTransformer
    except ImportError:
        raise ImportError(
            "Sentence-BERT is not installed. Run: pip install sentence-transformers"
        )

    CACHE_DIR.mkdir(parents=True, exist_ok=True)

    print("\\nLoading pretrained Sentence-BERT model...")
    bert_model = SentenceTransformer(
        MODEL_NAME,
        cache_folder=str(CACHE_DIR)
    )

    bert_data = {}

    for content_type, data in [("Movie", movies), ("TV Show", shows)]:

        print("\\nCreating embeddings for:", content_type)

        if data.empty:
            raise ValueError("There are no records available for " + content_type)

        metadata_text = build_metadata_text(data).tolist()

        embeddings = bert_model.encode(
            metadata_text,
            batch_size=32,
            show_progress_bar=True,
            normalize_embeddings=True
        )

        bert_data[content_type] = {
            "data": data.reset_index(drop=True),
            "embeddings": np.asarray(embeddings)
        }

        print("Number of titles:", len(data))
        print("Embedding shape:", bert_data[content_type]["embeddings"].shape)

    return bert_data


# STEP 2: Find the title entered by the user
def find_bert_title_index(data, title):

    matching_titles = data.index[
        data["title"].str.lower() == title.strip().lower()
    ].tolist()

    if len(matching_titles) == 0:
        raise ValueError("The title was not found in the selected category: " + title)

    if len(matching_titles) > 1:
        raise ValueError("More than one title has this name. Please use a unique title.")

    return matching_titles[0]


# STEP 3: Calculate semantic similarity
def get_bert_scores(bert_data, title, content_type="Movie"):

    data = bert_data[content_type]["data"]
    embeddings = bert_data[content_type]["embeddings"]

    title_index = find_bert_title_index(data, title)

    similarity_scores = cosine_similarity(
        embeddings[title_index].reshape(1, -1),
        embeddings
    ).flatten()

    similarity_scores[title_index] = -1

    return similarity_scores


# STEP 4: Return the top recommendations
def recommend_bert(bert_data, title, content_type="Movie", top_k=TOP_K):

    data = bert_data[content_type]["data"]
    similarity_scores = get_bert_scores(bert_data, title, content_type)

    recommended_indices = np.argsort(similarity_scores)[::-1][:top_k]

    result = data.iloc[recommended_indices][
        ["title", "type", "release_year", "listed_in"]
    ].copy()

    result["similarity"] = similarity_scores[recommended_indices]

    return result
