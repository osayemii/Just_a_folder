# Ensemble Recommender
# This file combines the outputs of the individual recommendation methods.
# Weighted Score Fusion combines similarity scores.
# Reciprocal Rank Fusion combines the positions of recommended titles.

import numpy as np
from config import TOP_K


# STEP 1: Weighted Score Fusion
def weighted_score_fusion(binary_scores, tfidf_scores, bert_scores,
                          title_index, top_k=TOP_K):

    # Min-max normalisation puts the three score sets on a common scale
    def normalise_scores(scores):

        scores = np.asarray(scores, dtype=float)
        normalised_scores = np.zeros(len(scores))

        # Exclude the query title from the normalisation
        valid_indices = np.arange(len(scores)) != title_index

        minimum_score = scores[valid_indices].min()
        maximum_score = scores[valid_indices].max()

        if maximum_score != minimum_score:
            normalised_scores[valid_indices] = (
                (scores[valid_indices] - minimum_score) /
                (maximum_score - minimum_score)
            )

        return normalised_scores

    binary_normalised = normalise_scores(binary_scores)
    tfidf_normalised = normalise_scores(tfidf_scores)
    bert_normalised = normalise_scores(bert_scores)

    # Equal weights are used as the starting baseline
    binary_weight = 1 / 3
    tfidf_weight = 1 / 3
    bert_weight = 1 / 3

    final_scores = (
        binary_weight * binary_normalised +
        tfidf_weight * tfidf_normalised +
        bert_weight * bert_normalised
    )

    final_scores[title_index] = -1

    recommended_indices = np.argsort(final_scores)[::-1][:top_k]

    return recommended_indices, final_scores


# STEP 2: Reciprocal Rank Fusion
def reciprocal_rank_fusion(binary_scores, tfidf_scores, bert_scores,
                           title_index, top_k=TOP_K, rrf_constant=60):

    rank_scores = np.zeros(len(binary_scores))

    # Process each recommendation method
    for scores in [binary_scores, tfidf_scores, bert_scores]:

        sorted_indices = np.argsort(scores)[::-1]

        title_ranks = np.empty(len(sorted_indices), dtype=int)
        title_ranks[sorted_indices] = np.arange(1, len(sorted_indices) + 1)

        rank_scores += 1 / (rrf_constant + title_ranks)

    rank_scores[title_index] = -1

    recommended_indices = np.argsort(rank_scores)[::-1][:top_k]

    return recommended_indices, rank_scores
