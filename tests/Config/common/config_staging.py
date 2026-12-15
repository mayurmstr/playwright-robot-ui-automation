"""Example of a second environment. Copy this file to config_<name>.py and run
with --variable env_name:<name>. Values come from environment variables so no
secrets are committed."""
import os

base_url = os.getenv("BASE_URL", "https://www.saucedemo.com")
api_base_url = os.getenv("API_BASE_URL", "https://jsonplaceholder.typicode.com")

login_username = os.getenv("APP_USERNAME", "")
login_password = os.getenv("APP_PASSWORD", "")
locked_out_username = os.getenv("APP_LOCKED_USERNAME", "locked_out_user")
