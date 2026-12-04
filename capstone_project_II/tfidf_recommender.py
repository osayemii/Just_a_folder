# TF-IDF Recommender
# This follows the normal ML workflow: prepare text, vectorise, calculate similarity.

import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
from data_preprocessing import build_metadata_text
from config import TOP_K


# STEP 1: Prepare TF-IDF vectors for Movies and TV Shows
def prepare_tfidf_data(movies, shows):

    tfidf_data = {}

    for content_type, data in [("Movie", movies), ("TV Show", shows)]:

        print("\\nPreparing TF-IDF vectors for:", content_type)

        if data.empty:
            raise ValueError("There are no records available for " + content_type)

        # Convert the selected metadata columns into text documents
        metadata_text = build_metadata_text(data)

        # Convert text into numerical TF-IDF vectors
        tfidf_vectorizer = TfidfVectorizer(
            stop_words="english",
            ngram_range=(1, 2),
            min_df=1,
            max_features=100000,
            sublinear_tf=True
        )

        tfidf_matrix = tfidf_vectorizer.fit_transform(metadata_text)

        tfidf_data[content_type] = {
            "data": data.reset_index(drop=True),
            "vectorizer": tfidf_vectorizer,
            "matrix": tfidf_matrix
        }

        print("Number of titles:", len(data))
        print("Number of text features:", len(tfidf_vectorizer.get_feature_names_out()))
        print("TF-IDF matrix shape:", tfidf_matrix.shape)

    return tfidf_data


# STEP 2: Find the title entered by the user
def find_tfidf_title_index(data, title):

    matching_titles = data.index[
        data["title"].str.lower() == title.strip().lower()
    ].tolist()

    if len(matching_titles) == 0:
        raise ValueError("The title was not found in the selected category: " + title)

    if len(matching_titles) > 1:
        raise ValueError("More than one title has this name. Please use a unique title.")

    return matching_titles[0]


# STEP 3: Calculate cosine similarity
def get_tfidf_scores(tfidf_data, title, content_type="Movie"):

    data = tfidf_data[content_type]["data"]
    tfidf_matrix = tfidf_data[content_type]["matrix"]

    title_index = find_tfidf_title_index(data, title)

    similarity_scores = cosine_similarity(
        tfidf_matrix[title_index],
        tfidf_matrix
    ).flatten()

    similarity_scores[title_index] = -1

    return similarity_scores


# STEP 4: Return the top recommendations
def recommend_tfidf(tfidf_data, title, content_type="Movie", top_k=TOP_K):

    data = tfidf_data[content_type]["data"]
    similarity_scores = get_tfidf_scores(tfidf_data, title, content_type)

    recommended_indices = np.argsort(similarity_scores)[::-1][:top_k]

    result = data.iloc[recommended_indices][
        ["title", "type", "release_year", "listed_in"]
    ].copy()

    result["similarity"] = similarity_scores[recommended_indices]

    return result
