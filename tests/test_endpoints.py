import json
import pytest
from fastapi.testclient import TestClient
from unittest.mock import MagicMock, patch


@pytest.fixture
def client():
    from main import app
    return TestClient(app)


@pytest.fixture
def mock_openai_response():
    response = MagicMock()
    response.choices = [MagicMock(message=MagicMock(content="Hola, ¿cómo estás?"))]
    lang_response = MagicMock()
    lang_response.choices = [MagicMock(message=MagicMock(content="en"))]
    with patch("translator.OpenAI") as mock_client_class:
        mock_client = MagicMock()
        mock_client.chat.completions.create.side_effect = [response, lang_response]
        mock_client_class.return_value = mock_client
        yield mock_client


@pytest.fixture
def mock_openai_response_no_auto():
    response = MagicMock()
    response.choices = [MagicMock(message=MagicMock(content="Bonjour, comment allez-vous?"))]
    with patch("translator.OpenAI") as mock_client_class:
        mock_client = MagicMock()
        mock_client.chat.completions.create.return_value = response
        mock_client_class.return_value = mock_client
        yield mock_client


@pytest.fixture
def mock_openai_batch_responses():
    responses = []
    for text, target in [("Hola", "es"), ("Bonjour", "fr"), ("Ciao", "it")]:
        resp = MagicMock()
        resp.choices = [MagicMock(message=MagicMock(content=text))]
        responses.append(resp)
    lang_resp = MagicMock()
    lang_resp.choices = [MagicMock(message=MagicMock(content="en"))]
    with patch("translator.OpenAI") as mock_client_class:
        mock_client = MagicMock()
        mock_client.chat.completions.create.side_effect = [*responses, lang_resp, lang_resp, lang_resp]
        mock_client_class.return_value = mock_client
        yield mock_client


# Health endpoint

class TestHealthEndpoint:
    def test_health_returns_ok(self, client):
        response = client.get("/")
        assert response.status_code == 200
        assert response.json() == {"status": "ok"}


# Languages endpoint

class TestLanguagesEndpoint:
    def test_list_languages_returns_all(self, client):
        response = client.get("/languages")
        assert response.status_code == 200
        data = response.json()
        assert "languages" in data
        assert len(data["languages"]) > 0
        # Check structure of each language
        for lang in data["languages"]:
            assert "code" in lang
            assert "name" in lang
            assert "native_name" in lang

    def test_list_languages_contains_expected(self, client):
        response = client.get("/languages")
        codes = {lang["code"] for lang in response.json()["languages"]}
        assert "en" in codes
        assert "es" in codes
        assert "fr" in codes
        assert "de" in codes
        assert "zh" in codes
        assert "ja" in codes
        assert "auto" in codes


# Translate endpoint

class TestTranslateEndpoint:
    def test_translate_success_auto_detect(self, client, mock_openai_response):
        payload = {
            "source_text": "Hello, how are you?",
            "source_language": "auto",
            "target_language": "es"
        }
        response = client.post("/translate", json=payload)
        assert response.status_code == 200
        data = response.json()
        assert data["translated_text"] == "Hola, ¿cómo estás?"
        assert data["source_language"] == "en"
        assert data["target_language"] == "es"

    def test_translate_success_with_source(self, client, mock_openai_response_no_auto):
        payload = {
            "source_text": "Hello, how are you?",
            "source_language": "en",
            "target_language": "fr"
        }
        response = client.post("/translate", json=payload)
        assert response.status_code == 200
        data = response.json()
        assert data["translated_text"] == "Bonjour, comment allez-vous?"
        assert data["source_language"] == "en"
        assert data["target_language"] == "fr"

    def test_translate_with_context(self, client, mock_openai_response_no_auto):
        payload = {
            "source_text": "Hello, how are you?",
            "source_language": "en",
            "target_language": "fr",
            "context": "formal business email"
        }
        response = client.post("/translate", json=payload)
        assert response.status_code == 200
        data = response.json()
        assert "translated_text" in data

    def test_translate_unsupported_source_language(self, client):
        payload = {
            "source_text": "Hello",
            "source_language": "xx",
            "target_language": "es"
        }
        response = client.post("/translate", json=payload)
        assert response.status_code == 400

    def test_translate_unsupported_target_language(self, client):
        payload = {
            "source_text": "Hello",
            "source_language": "en",
            "target_language": "xx"
        }
        response = client.post("/translate", json=payload)
        assert response.status_code == 400

    def test_translate_missing_source_text(self, client):
        payload = {
            "source_language": "en",
            "target_language": "es"
        }
        response = client.post("/translate", json=payload)
        assert response.status_code == 422

    def test_translate_missing_target_language(self, client):
        payload = {
            "source_text": "Hello",
            "source_language": "en"
        }
        response = client.post("/translate", json=payload)
        assert response.status_code == 422


# Batch translate endpoint

class TestBatchTranslateEndpoint:
    def test_batch_success(self, client, mock_openai_batch_responses):
        payload = {
            "texts": ["Hello", "Goodbye", "Thank you"],
            "source_language": "en",
            "target_language": "auto"
        }
        response = client.post("/translate/batch", json=payload)
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 3
        for item in data:
            assert "translated_text" in item
            assert "source_language" in item
            assert "target_language" in item

    def test_batch_empty_list(self, client):
        payload = {
            "texts": [],
            "source_language": "en",
            "target_language": "es"
        }
        response = client.post("/translate/batch", json=payload)
        assert response.status_code == 200
        assert response.json() == []

    def test_batch_unsupported_source_language(self, client):
        payload = {
            "texts": ["Hello"],
            "source_language": "xx",
            "target_language": "es"
        }
        response = client.post("/translate/batch", json=payload)
        assert response.status_code == 400

    def test_batch_unsupported_target_language(self, client):
        payload = {
            "texts": ["Hello"],
            "source_language": "en",
            "target_language": "xx"
        }
        response = client.post("/translate/batch", json=payload)
        assert response.status_code == 400

    def test_batch_missing_texts(self, client):
        payload = {
            "source_language": "en",
            "target_language": "es"
        }
        response = client.post("/translate/batch", json=payload)
        assert response.status_code == 422


# OpenAPI schema

class TestOpenAPISchema:
    def test_openapi_schema_exists(self, client):
        response = client.get("/openapi.json")
        assert response.status_code == 200
        assert "openapi" in response.json()

    def test_openapi_has_all_paths(self, client):
        response = client.get("/openapi.json")
        paths = response.json()["paths"]
        assert "/" in paths
        assert "/languages" in paths
        assert "/translate" in paths
        assert "/translate/batch" in paths

    def test_openapi_has_request_bodies(self, client):
        response = client.get("/openapi.json")
        translate_schema = response.json()["paths"]["/translate"]["post"]
        assert "requestBody" in translate_schema
        assert "content" in translate_schema["requestBody"]

    def test_openapi_has_response_schemas(self, client):
        response = client.get("/openapi.json")
        translate_schema = response.json()["paths"]["/translate"]["post"]
        assert "responses" in translate_schema
        assert "200" in translate_schema["responses"]
