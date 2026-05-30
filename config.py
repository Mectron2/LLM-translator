from dotenv import load_dotenv
import os

load_dotenv()

API_BASE_URL = os.getenv("API_BASE_URL", "https://api.openai.com/v1")
API_KEY = os.getenv("API_KEY", "your-api-key-here")
MODEL = os.getenv("MODEL", "gpt-4o-mini")
