import streamlit as st
from training import recommend

st.set_page_config(page_title="Netflix Recommender", page_icon="🎬")

st.title("Netflix Movie & TV Show Recommender")
st.write("Enter a movie or TV show title to discover five similar titles.")

movie_tvshow_name = st.text_input("Movie or TV show title", placeholder="e.g. The Conjuring")

if st.button("Get Recommendations", type="primary"):
    if not movie_tvshow_name.strip():
        st.warning("Enter a movie or TV show title first.")
    else:
        results = recommend(movie_tvshow_name.strip())

        if results is None:
            st.error(f"{movie_tvshow_name.title()} was not found in the Netflix dataset.")
        else:
            st.subheader(f"Because you like {movie_tvshow_name.strip().title()}, you may also like:")
            st.dataframe(results.reset_index(drop=True), hide_index=True,)
