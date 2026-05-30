from dotenv import load_dotenv
import os

load_dotenv()

API_BASE_URL = os.getenv("API_BASE_URL", "https://localhost:1234/v1")
API_KEY = os.getenv("API_KEY", "dummy_api_key")
MODEL = os.getenv("MODEL", "qwen/qwen3.5-9b")
