# Netflix Recommendation System
# Main execution file
# The steps are kept in sequence so the complete workflow is easy to follow.

import pandas as pd

from data_preprocessing import load_and_prepare
from binary_recommender import (
    prepare_binary_data,
    find_title_index,
    get_binary_scores,
    recommend_binary
)
from tfidf_recommender import (
    prepare_tfidf_data,
    get_tfidf_scores,
    recommend_tfidf
)
from bert_recommender import (
    prepare_bert_data,
    get_bert_scores,
    recommend_bert
)
from ensemble_recommender import (
    weighted_score_fusion,
    reciprocal_rank_fusion
)
from config import TOP_K


# STEP 1: Enter the title and recommendation method
# Change these values when testing another title or model.

title_to_search = "Stranger Things"
content_type = "TV Show"

# Available methods: binary, tfidf, bert, ensemble
selected_model = "tfidf"


# STEP 2: Load and preprocess the Netflix dataset
print("\\n========== DATA PREPROCESSING ==========")

all_data, movies, tv_shows = load_and_prepare()

print("\\nMovies dataset:", movies.shape)
print("TV Shows dataset:", tv_shows.shape)


# STEP 3: Prepare the required recommendation model
if selected_model == "binary" or selected_model == "ensemble":

    print("\\n========== BINARY FEATURE MATRIX ==========")
    binary_data = prepare_binary_data(movies, tv_shows)

if selected_model == "tfidf" or selected_model == "ensemble":

    print("\\n========== TF-IDF ==========")
    tfidf_data = prepare_tfidf_data(movies, tv_shows)

if selected_model == "bert" or selected_model == "ensemble":

    print("\\n========== SENTENCE-BERT ==========")
    bert_data = prepare_bert_data(movies, tv_shows)


# STEP 4: Generate recommendations
print("\\n========== RECOMMENDATIONS ==========")
print("Search title:", title_to_search)
print("Content type:", content_type)

if selected_model == "binary":

    recommendations = recommend_binary(
        binary_data,
        title_to_search,
        content_type,
        TOP_K
    )

    print("\\nBinary Matrix Recommendations")
    print(recommendations.to_string(index=False))

elif selected_model == "tfidf":

    recommendations = recommend_tfidf(
        tfidf_data,
        title_to_search,
        content_type,
        TOP_K
    )

    print("\\nTF-IDF Recommendations")
    print(recommendations.to_string(index=False))

elif selected_model == "bert":

    recommendations = recommend_bert(
        bert_data,
        title_to_search,
        content_type,
        TOP_K
    )

    print("\\nSentence-BERT Recommendations")
    print(recommendations.to_string(index=False))

elif selected_model == "ensemble":

    # Get the similarity scores from the three recommendation methods
    binary_scores = get_binary_scores(
        binary_data,
        title_to_search,
        content_type
    )

    tfidf_scores = get_tfidf_scores(
        tfidf_data,
        title_to_search,
        content_type
    )

    bert_scores = get_bert_scores(
        bert_data,
        title_to_search,
        content_type
    )

    # Find the row number of the title used for the search
    selected_data = binary_data[content_type]["data"]
    title_index = find_title_index(selected_data, title_to_search)

    # Combine the three methods using Weighted Score Fusion
    weighted_indices, weighted_scores = weighted_score_fusion(
        binary_scores,
        tfidf_scores,
        bert_scores,
        title_index,
        TOP_K
    )

    weighted_recommendations = selected_data.iloc[weighted_indices][
        ["title", "type", "release_year", "listed_in"]
    ].copy()

    weighted_recommendations["ensemble_score"] = weighted_scores[weighted_indices]

    print("\\nWeighted Score Fusion Recommendations")
    print(weighted_recommendations.to_string(index=False))

    # Combine the three methods using Reciprocal Rank Fusion
    rrf_indices, rrf_scores = reciprocal_rank_fusion(
        binary_scores,
        tfidf_scores,
        bert_scores,
        title_index,
        TOP_K
    )

    rrf_recommendations = selected_data.iloc[rrf_indices][
        ["title", "type", "release_year", "listed_in"]
    ].copy()

    rrf_recommendations["rrf_score"] = rrf_scores[rrf_indices]

    print("\\nReciprocal Rank Fusion Recommendations")
    print(rrf_recommendations.to_string(index=False))

else:

    print("Invalid model selected. Choose binary, tfidf, bert or ensemble.")
