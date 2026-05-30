import pytest
from unittest.mock import MagicMock, patch
from fastapi.testclient import TestClient
from main import app


@pytest.fixture
def client():
    return TestClient(app)


@pytest.fixture
def mock_openai_response():
    response = MagicMock()
    response.choices = [MagicMock(message=MagicMock(content="Hola, ¿cómo estás?"))]
    lang_response = MagicMock()
    lang_response.choices = [MagicMock(message=MagicMock(content="es"))]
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
def mock_openai_empty_response():
    response = MagicMock()
    response.choices = [MagicMock(message=MagicMock(content=None))]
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
