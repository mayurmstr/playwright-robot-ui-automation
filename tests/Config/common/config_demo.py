"""Environment: public Sauce Labs demo store (https://www.saucedemo.com).

The credentials below are the public demo accounts printed on the site's own
login page. For a real application, read secrets from environment variables
instead of committing them, e.g. os.getenv("APP_PASSWORD").
"""
import os

base_url = os.getenv("BASE_URL", "https://www.saucedemo.com")
api_base_url = os.getenv("API_BASE_URL", "https://jsonplaceholder.typicode.com")

login_username = os.getenv("APP_USERNAME", "standard_user")
login_password = os.getenv("APP_PASSWORD", "secret_sauce")
locked_out_username = "locked_out_user"
