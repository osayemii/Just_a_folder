# Evaluation of the Recommendation Models
# Relevance labels must be reviewed and supplied independently.
# The program does not create fake relevance labels.

import pandas as pd


# STEP 1: Load the relevance-label file
def load_relevance_labels(file_path):

    labels = pd.read_csv(file_path)

    required_columns = [
        "query_title",
        "candidate_title",
        "type",
        "relevant"
    ]

    for column in required_columns:
        if column not in labels.columns:
            raise ValueError("Missing column in relevance labels: " + column)

    if labels.empty:
        raise ValueError("The relevance-label file is empty.")

    labels["relevant"] = pd.to_numeric(labels["relevant"], errors="coerce")

    if labels["relevant"].isnull().any():
        raise ValueError("The relevant column must contain only 0 or 1.")

    if not labels["relevant"].isin([0, 1]).all():
        raise ValueError("The relevant column must contain only 0 or 1.")

    return labels


# STEP 2: Calculate Precision@K, Recall@K and F1@K
def calculate_metrics(recommended_titles, relevant_titles, k=5):

    recommended_titles = list(recommended_titles)[:k]
    relevant_titles = set(relevant_titles)

    correct_recommendations = 0

    for title in recommended_titles:
        if title in relevant_titles:
            correct_recommendations += 1

    precision = correct_recommendations / k

    if len(relevant_titles) > 0:
        recall = correct_recommendations / len(relevant_titles)
    else:
        recall = 0

    if precision + recall > 0:
        f1_score = 2 * (precision * recall) / (precision + recall)
    else:
        f1_score = 0

    return precision, recall, f1_score


# STEP 3: Evaluate recommendations for every labelled query
def evaluate_model(recommendation_function, labels, k=5):

    evaluation_results = []

    grouped_labels = labels.groupby(["query_title", "type"])

    for (query_title, content_type), group in grouped_labels:

        relevant_titles = group[
            group["relevant"] == 1
        ]["candidate_title"].tolist()

        if len(relevant_titles) == 0:
            continue

        recommendations = recommendation_function(
            query_title,
            content_type
        )

        precision, recall, f1_score = calculate_metrics(
            recommendations["title"].tolist(),
            relevant_titles,
            k
        )

        evaluation_results.append({
            "query_title": query_title,
            "type": content_type,
            "precision_at_5": precision,
            "recall_at_5": recall,
            "f1_at_5": f1_score
        })

    return pd.DataFrame(evaluation_results)
