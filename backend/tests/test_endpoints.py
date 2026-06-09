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
    response.choices = [
        MagicMock(
            message=MagicMock(
                content='{"translated_text":"Hola, como estas?","source_language":"en"}'
            )
        )
    ]
    with patch("translator.OpenAI") as mock_client_class:
        mock_client = MagicMock()
        mock_client.chat.completions.create.return_value = response
        mock_client_class.return_value = mock_client
        yield mock_client


@pytest.fixture
def mock_openai_response_no_auto():
    response = MagicMock()
    response.choices = [
        MagicMock(message=MagicMock(content="Bonjour, comment allez-vous?"))
    ]
    with patch("translator.OpenAI") as mock_client_class:
        mock_client = MagicMock()
        mock_client.chat.completions.create.return_value = response
        mock_client_class.return_value = mock_client
        yield mock_client


@pytest.fixture
def mock_openai_batch_responses():
    responses = []
    for text in ["Hola", "Bonjour", "Ciao"]:
        response = MagicMock()
        response.choices = [MagicMock(message=MagicMock(content=text))]
        responses.append(response)
    with patch("translator.OpenAI") as mock_client_class:
        mock_client = MagicMock()
        mock_client.chat.completions.create.side_effect = responses
        mock_client_class.return_value = mock_client
        yield mock_client


class TestHealthEndpoint:
    def test_health_returns_ok(self, client):
        response = client.get("/")

        assert response.status_code == 200
        assert response.json() == {"status": "ok"}


class TestLanguagesEndpoint:
    def test_list_languages_returns_all(self, client):
        response = client.get("/languages")

        assert response.status_code == 200
        data = response.json()
        assert "languages" in data
        assert len(data["languages"]) > 0
        for language in data["languages"]:
            assert "code" in language
            assert "name" in language
            assert "native_name" in language

    def test_list_languages_contains_expected(self, client):
        response = client.get("/languages")
        codes = {language["code"] for language in response.json()["languages"]}

        assert {"auto", "en", "es", "fr", "de", "zh", "ja"}.issubset(codes)


class TestTranslateEndpoint:
    def test_translate_success_auto_detect(self, client, mock_openai_response):
        response = client.post(
            "/translate",
            json={
                "source_text": "Hello, how are you?",
                "source_language": "auto",
                "target_language": "es",
            },
        )

        assert response.status_code == 200
        data = response.json()
        assert data["translated_text"] == "Hola, como estas?"
        assert data["source_language"] == "en"
        assert data["target_language"] == "es"
        assert mock_openai_response.chat.completions.create.call_count == 1

    def test_translate_success_with_source(
        self, client, mock_openai_response_no_auto
    ):
        response = client.post(
            "/translate",
            json={
                "source_text": "Hello, how are you?",
                "source_language": "en",
                "target_language": "fr",
            },
        )

        assert response.status_code == 200
        data = response.json()
        assert data["translated_text"] == "Bonjour, comment allez-vous?"
        assert data["source_language"] == "en"
        assert data["target_language"] == "fr"

    def test_translate_with_context(self, client, mock_openai_response_no_auto):
        response = client.post(
            "/translate",
            json={
                "source_text": "Hello",
                "source_language": "en",
                "target_language": "fr",
                "context": "formal business email",
            },
        )

        assert response.status_code == 200
        assert "translated_text" in response.json()

    def test_translate_unsupported_source_language(self, client):
        response = client.post(
            "/translate",
            json={
                "source_text": "Hello",
                "source_language": "xx",
                "target_language": "es",
            },
        )

        assert response.status_code == 400

    def test_translate_unsupported_target_language(self, client):
        response = client.post(
            "/translate",
            json={
                "source_text": "Hello",
                "source_language": "en",
                "target_language": "xx",
            },
        )

        assert response.status_code == 400

    def test_translate_missing_source_text(self, client):
        response = client.post(
            "/translate",
            json={"source_language": "en", "target_language": "es"},
        )

        assert response.status_code == 422

    def test_translate_missing_target_language(self, client):
        response = client.post(
            "/translate",
            json={"source_text": "Hello", "source_language": "en"},
        )

        assert response.status_code == 422


class TestBatchTranslateEndpoint:
    def test_batch_success(self, client, mock_openai_batch_responses):
        response = client.post(
            "/translate/batch",
            json={
                "texts": ["Hello", "Goodbye", "Thank you"],
                "source_language": "en",
                "target_language": "es",
            },
        )

        assert response.status_code == 200
        data = response.json()
        assert len(data) == 3
        for item in data:
            assert "translated_text" in item
            assert "source_language" in item
            assert "target_language" in item

    def test_batch_empty_list(self, client):
        response = client.post(
            "/translate/batch",
            json={"texts": [], "source_language": "en", "target_language": "es"},
        )

        assert response.status_code == 200
        assert response.json() == []

    def test_batch_unsupported_source_language(self, client):
        response = client.post(
            "/translate/batch",
            json={"texts": ["Hello"], "source_language": "xx", "target_language": "es"},
        )

        assert response.status_code == 400

    def test_batch_unsupported_target_language(self, client):
        response = client.post(
            "/translate/batch",
            json={"texts": ["Hello"], "source_language": "en", "target_language": "xx"},
        )

        assert response.status_code == 400

    def test_batch_missing_texts(self, client):
        response = client.post(
            "/translate/batch",
            json={"source_language": "en", "target_language": "es"},
        )

        assert response.status_code == 422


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
