# Import the recommender function
from training import recommend

RED = '\u001B[31m'
BLUE = '\u001B[34m'
DEFAULT = '\u001B[30m'

movie_tvshow_name = 'Zubaan2'

# Test the recommender with a sample movie
if not movie_tvshow_name.strip():
    print(f'{RED}Invalid syntax!{DEFAULT}')
else:
    print(f"Since you like {BLUE}{movie_tvshow_name.title()}{DEFAULT}, you can also watch:")
    recommendations = recommend(movie_tvshow_name)
    
    if recommendations is not None:
        print(recommendations.to_string(index=False))
        print("\nNumber of recommendations:", len(recommendations))
