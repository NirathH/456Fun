# Fit Check Archetecture by Nirath Husan

![Fit Check Architecture](./entity_diagram.png)
![Fit Check Architecture](./sequence_diagram.png_diagram.png)
![Fit Check Architecture](./system_architecture.png_diagram.png)


Fit Check is built around two main components: a website hosted on Vercel and a Chrome extension (with both connected to a Supabase backend).
Users sign up on the website and complete an initial style survey. That data is stored in Supabase and used by the Chrome extension (only available if the user is logged in) to:

- Determine if a product fits their preferences,
- Ask for reviews after purchases (or simply you can submit a review on a product you have purchased)
- Pass reviews into a Sentiment Analysis Model, which feeds into an LLM Engine connected to a product/shop database for smart recommendations that is viewable on the webiste