import pytest
from fastapi.testclient import TestClient
from main import app
from unittest.mock import MagicMock, patch


@pytest.fixture
def client():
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
    for text in ["Hola", "Bonjour", "Ciao"]:
        response = MagicMock()
        response.choices = [MagicMock(message=MagicMock(content=text))]
        responses.append(response)
    with patch("translator.OpenAI") as mock_client_class:
        mock_client = MagicMock()
        mock_client.chat.completions.create.side_effect = responses
        mock_client_class.return_value = mock_client
        yield mock_client
