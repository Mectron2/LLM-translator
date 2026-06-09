import pytest
from translator import _build_system_prompt, translate_text
from unittest.mock import patch


def test_build_system_prompt_auto():
    prompt = _build_system_prompt("auto", "es", None)

    assert "auto-detect" in prompt
    assert "Spanish" in prompt
    assert "valid JSON only" in prompt
    assert "source_language" in prompt
    assert "Context:" not in prompt


def test_build_system_prompt_with_context():
    prompt = _build_system_prompt("en", "fr", "formal business")

    assert "English" in prompt
    assert "French" in prompt
    assert "Context: formal business" in prompt


def test_build_system_prompt_no_context():
    prompt = _build_system_prompt("en", "ja", None)

    assert "English" in prompt
    assert "Japanese" in prompt
    assert "Context:" not in prompt


def test_translate_text_with_auto_detection(mock_openai_response):
    translated, detected = translate_text(
        text="Hello, how are you?",
        source_language="auto",
        target_language="es",
        context=None,
    )

    assert translated == "Hola, como estas?"
    assert detected == "en"
    assert mock_openai_response.chat.completions.create.call_count == 1


def test_translate_text_with_specified_source(mock_openai_response_no_auto):
    translated, detected = translate_text(
        text="Hello, how are you?",
        source_language="en",
        target_language="fr",
        context=None,
    )

    assert translated == "Bonjour, comment allez-vous?"
    assert detected == "en"


def test_translate_text_with_context(mock_openai_response_no_auto):
    with patch("translator._build_system_prompt") as mock_prompt:
        mock_prompt.return_value = "system prompt"

        translate_text(
            text="Hello",
            source_language="en",
            target_language="fr",
            context="formal business",
        )

        mock_prompt.assert_called_once_with("en", "fr", "formal business")


def test_translate_text_empty_response_raises(mock_openai_empty_response):
    with pytest.raises(ValueError, match="Translation returned empty response"):
        translate_text(
            text="Hello",
            source_language="en",
            target_language="fr",
            context=None,
        )
