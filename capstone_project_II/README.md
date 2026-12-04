# Netflix Recommendation System — Capstone Project II

## Project overview
This project compares content-based recommendation methods using Netflix
metadata. It does not use collaborative filtering because the supplied dataset
does not contain user IDs, viewing history, user ratings or user-item interactions.

## Recommendation methods
1. Binary feature matrix with cosine similarity.
2. TF-IDF text vectors with cosine similarity.
3. Pretrained Sentence-BERT embeddings with cosine similarity.
4. Ensemble recommendation using Weighted Score Fusion and Reciprocal Rank Fusion.

Each method is kept in a separate Python file. The code follows a step-by-step
execution style with section comments, descriptive variable names and printed
intermediate results.

## Dataset
Place netflix_titles.csv in this folder.

The supplied dataset contains 8,808 records. The default preprocessing rule
removes rows missing cast, country or Netflix content-classification rating.
The rating field is a Netflix content classification such as TV-MA or PG-13;
it is not a viewer rating.

Movies and TV Shows are processed separately. The Movie binary feature matrix
includes director; the TV Show binary feature matrix uses the common features.

## Install dependencies
Run these commands in PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

## Run the project
Open run_recommender.py and edit the three values near the top:

- title_to_search
- content_type
- selected_model

Available model values: binary, tfidf, bert, ensemble.

Then run:

```powershell
python run_recommender.py
```

Sentence-BERT uses the pretrained sentence-transformers/all-MiniLM-L6-v2
model. The first run may download model files and take longer.

## Evaluation
Fill relevance_labels_template.csv with independently reviewed examples.
The required columns are query_title, candidate_title, type and relevant.
Use 1 for relevant and 0 for not relevant.

Evaluation uses Precision@5, Recall@5 and F1@5. Do not invent relevance labels.
MSE and MAE are not appropriate for raw similarity rankings without numeric
ground-truth targets.

## Important notes
- Binary, TF-IDF and Sentence-BERT are alternative metadata representations.
- The ensemble combines their similarity scores or ranks.
- Ensemble recommendation is still content-based recommendation.
- Similarity scores represent metadata similarity, not the probability that a
  particular user will watch a title.
- The original CSV is not overwritten. Cleaned datasets are saved in outputs/.
