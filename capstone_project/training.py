# Import the required libraries
import pandas as pd
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.metrics.pairwise import cosine_similarity

# ----- PREPROCESSING -----

# Load the Netflix dataset
data = pd.read_csv("netflix_titles.csv")

# Drop rows with missing values in cast, country and rating
data = data.dropna(
    subset=["cast", "country", "rating"],
    ignore_index=True
)

data = data.drop(columns=['show_id', 'date_added', 'release_year', 'duration', 'description'])
data.head()

# Split the data into Movies and TV Shows
movies = data[data["type"] == "Movie"].reset_index(drop=True)
movies.to_csv('movies.csv')

tv_shows = data[data["type"] == "TV Show"].reset_index(drop=True)
tv_shows.to_csv('tv_shows.csv')


# ----- MOVIE FEATURE -----
# Extract movie features
movie_actors = movies["cast"].apply(
    lambda value: [actor.strip() for actor in value.split(",")]
)

movie_directors = movies["director"].fillna("").apply(
    lambda value: [director.strip() for director in value.split(",") if director.strip()]
)

movie_countries = movies["country"].apply(
    lambda value: [country.strip() for country in value.split(",")]
)

movie_genres = movies["listed_in"].apply(
    lambda value: [genre.strip() for genre in value.split(",")]
)

movie_ratings = movies["rating"].apply(
    lambda value: [value.strip()]
)


# Convert movie features into text documents for CountVectorizer
def create_feature_documents(feature_groups, feature_names):
    documents = []

    for feature_values in zip(*feature_groups):
        tokens = []

        for feature_name, values in zip(feature_names, feature_values):
            tokens.extend(
                feature_name + "_" + "_".join(value.lower().split())
                for value in values
                if value
            )

        documents.append(" ".join(tokens))

    return documents


movie_documents = create_feature_documents(
    [
        movie_actors,
        movie_directors,
        movie_countries,
        movie_genres,
        movie_ratings
    ],
    ["actor", "director", "country", "genre", "rating"]
)

movie_vectorizer = CountVectorizer(binary=True)
movie_feature_matrix = movie_vectorizer.fit_transform(movie_documents)


# ----- TV SHOW FEATURE -----
# Extract TV show features
tv_actors = tv_shows["cast"].apply(
    lambda value: [actor.strip() for actor in value.split(",")]
)

tv_countries = tv_shows["country"].apply(
    lambda value: [country.strip() for country in value.split(",")]
)

tv_genres = tv_shows["listed_in"].apply(
    lambda value: [genre.strip() for genre in value.split(",")]
)

tv_ratings = tv_shows["rating"].apply(
    lambda value: [value.strip()]
)


# Convert TV show features into text documents for CountVectorizer
tv_documents = create_feature_documents(
    [
        tv_actors,
        tv_countries,
        tv_genres,
        tv_ratings
    ],
    ["actor", "country", "genre", "rating"]
)

tv_vectorizer = CountVectorizer(binary=True)
tv_feature_matrix = tv_vectorizer.fit_transform(tv_documents)


# Recommend similar movies
def recommend_movies(title):
    movie_index = movies[movies["title"].str.lower() == title.lower()].index

    if len(movie_index) == 0:
        return None

    movie_index = movie_index[0]

    # Calculate cosine similarity between the selected movie and all movies
    similarity_scores = cosine_similarity(
        movie_feature_matrix[movie_index:movie_index + 1],
        movie_feature_matrix
    ).flatten()

    # Sort similarity scores and get the top five movies
    similar_movie_indices = similarity_scores.argsort()[::-1]
    similar_movie_indices = similar_movie_indices[similar_movie_indices != movie_index][:5]

    return movies.iloc[similar_movie_indices][["title", "type", "country", "rating", "listed_in"]]


# Recommend similar TV shows
def recommend_tv_shows(title):
    tv_index = tv_shows[tv_shows["title"].str.lower() == title.lower()].index

    if len(tv_index) == 0:
        return None

    tv_index = tv_index[0]

    # Calculate cosine similarity between the selected TV show and all TV shows
    similarity_scores = cosine_similarity(
        tv_feature_matrix[tv_index:tv_index + 1],
        tv_feature_matrix
    ).flatten()

    # Sort similarity scores and get the top five TV shows
    similar_tv_indices = similarity_scores.argsort()[::-1]
    similar_tv_indices = similar_tv_indices[similar_tv_indices != tv_index][:5]

    return tv_shows.iloc[similar_tv_indices][["title", "type", "country", "rating", "listed_in"]]


# General recommender function
def recommend(title):
    movie_result = recommend_movies(title)

    if movie_result is not None:
        return movie_result

    tv_result = recommend_tv_shows(title)

    if tv_result is not None:
        return tv_result

    print("Title not found in the Netflix dataset.")
    return None
