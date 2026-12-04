# Binary Feature Matrix Recommender
# This file uses the same step-by-step approach used in the Semester 4 ML examples.

import numpy as np
import pandas as pd
from sklearn.preprocessing import MultiLabelBinarizer
from sklearn.metrics.pairwise import cosine_similarity
from config import COMMON_FEATURES, TOP_K


# STEP 1: Prepare the binary feature matrix
def prepare_binary_data(movies, shows):

    binary_data = {}

    # Process Movies and TV Shows separately
    for content_type, data in [("Movie", movies), ("TV Show", shows)]:

        print("\\nPreparing binary matrix for:", content_type)

        if content_type == "Movie":
            selected_features = COMMON_FEATURES + ["director"]
        else:
            selected_features = COMMON_FEATURES

        feature_records = []

        # Convert each title's metadata into feature tokens
        for index, row in data.iterrows():

            feature_values = []

            for column in selected_features:
                values = str(row[column]).split(",")

                for value in values:
                    value = value.strip().lower()

                    if value != "":
                        feature_values.append(column + "=" + value)

            feature_records.append(list(set(feature_values)))

        # Convert the feature tokens into 0/1 values
        binary_encoder = MultiLabelBinarizer()
        binary_matrix = binary_encoder.fit_transform(feature_records)

        binary_data[content_type] = {
            "data": data.reset_index(drop=True),
            "matrix": binary_matrix,
            "features": binary_encoder.classes_
        }

        print("Number of titles:", len(data))
        print("Number of binary features:", len(binary_encoder.classes_))
        print("Binary matrix shape:", binary_matrix.shape)

    return binary_data


# STEP 2: Find the title entered by the user
def find_title_index(data, title):

    matching_titles = data.index[
        data["title"].str.lower() == title.strip().lower()
    ].tolist()

    if len(matching_titles) == 0:
        raise ValueError("The title was not found in the selected category: " + title)

    if len(matching_titles) > 1:
        raise ValueError("More than one title has this name. Please use a unique title.")

    return matching_titles[0]


# STEP 3: Calculate cosine similarity
def get_binary_scores(binary_data, title, content_type="Movie"):

    data = binary_data[content_type]["data"]
    matrix = binary_data[content_type]["matrix"]

    title_index = find_title_index(data, title)

    similarity_scores = cosine_similarity(
        matrix[title_index].reshape(1, -1),
        matrix
    ).flatten()

    # Do not recommend the title used as the query
    similarity_scores[title_index] = -1

    return similarity_scores


# STEP 4: Display the top recommendations
def recommend_binary(binary_data, title, content_type="Movie", top_k=TOP_K):

    data = binary_data[content_type]["data"]
    similarity_scores = get_binary_scores(binary_data, title, content_type)

    recommended_indices = np.argsort(similarity_scores)[::-1][:top_k]

    result = data.iloc[recommended_indices][
        ["title", "type", "release_year", "listed_in"]
    ].copy()

    result["similarity"] = similarity_scores[recommended_indices]

    return result
