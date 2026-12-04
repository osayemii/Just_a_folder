# Just_a_folder

**School:** Aptech

**Bio:** A collection of programming, software development, and AI/ML projects maintained across Aptech coursework and independent development.

**Description:** A multi-project workspace organized by project folder. Each directory contains its own source code, dependencies, assets, and project-specific documentation.

## Root folders

| Folder | Stack | What it contains |
| --- | --- | --- |
| capstone_project/ | Python, pandas, scikit-learn, Streamlit | Initial Netflix content-based recommendation system using metadata preprocessing and cosine similarity. |
| capstone_project_II/ | Python, pandas, NumPy, scikit-learn, Sentence-BERT | Extended Netflix recommender comparing binary feature matrices, TF-IDF, Sentence-BERT embeddings, and ensemble ranking, with evaluation utilities. |
| faniverse_main/ | Flutter, Dart, Firebase, Cloudinary, Node.js | FaniVerse fandom community application with feeds, communities, marketplace, events, authentication, notifications, and media uploads. |

Only the main project folders are listed. Generated build output, package caches, Python bytecode, local IDE settings, and virtual environments are excluded.

## Running the projects

There is no single entry point for the entire repository. Open the relevant project folder and follow its README and dependency instructions.

### Netflix recommender — initial implementation

~~~bash
cd capstone_project
pip install pandas scikit-learn streamlit
python recommender.py
~~~

To launch the Streamlit interface:

~~~bash
streamlit run streamlit_app.py
~~~

### Netflix recommender — Capstone Project II

~~~powershell
cd capstone_project_II
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python run_recommender.py
~~~

See capstone_project_II/README.md for model selection, evaluation, and dataset details. Sentence-BERT may download its pretrained model on first use.

### FaniVerse

~~~bash
cd faniverse_main
flutter pub get
flutter run
~~~

Configure the required Firebase and media-upload settings for your own development environment before running the application. Do not commit private credentials or local environment files.

## Repository structure

Each project is maintained independently inside this repository. Dependencies and setup instructions are project-specific; installing one project's requirements does not configure the others.

## Notes

- This repository groups related projects from the local Just_a_folder directory.
- Project-specific READMEs provide more detailed explanations and setup instructions.
- Keep generated files, local configuration, and credentials out of version control.
