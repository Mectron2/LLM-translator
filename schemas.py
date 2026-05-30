from pydantic import BaseModel, Field
from typing import Optional, Literal

LANGUAGE_OPTIONS = [
    Literal["auto", "en", "es", "fr", "de", "it", "pt", "ru", "zh", "ja", "ko", "ar", "hi", "tr", "nl", "pl", "sv", "da", "fi", "no", "cs", "uk", "ro", "hu", "el", "th", "vi", "id", "ms", "bg", "hr"],
]

LANGUAGE_NAMES = {
    "auto": ("Auto-detect", "Auto-detect"),
    "en": ("English", "English"),
    "es": ("Spanish", "Español"),
    "fr": ("French", "Français"),
    "de": ("German", "Deutsch"),
    "it": ("Italian", "Italiano"),
    "pt": ("Portuguese", "Português"),
    "ru": ("Russian", "Русский"),
    "zh": ("Chinese", "中文"),
    "ja": ("Japanese", "日本語"),
    "ko": ("Korean", "한국어"),
    "ar": ("Arabic", "العربية"),
    "hi": ("Hindi", "हिन्दी"),
    "tr": ("Turkish", "Türkçe"),
    "nl": ("Dutch", "Nederlands"),
    "pl": ("Polish", "Polski"),
    "sv": ("Swedish", "Svenska"),
    "da": ("Danish", "Dansk"),
    "fi": ("Finnish", "Suomi"),
    "no": ("Norwegian", "Norsk"),
    "cs": ("Czech", "Čeština"),
    "uk": ("Ukrainian", "Українська"),
    "ro": ("Romanian", "Română"),
    "hu": ("Hungarian", "Magyar"),
    "el": ("Greek", "Ελληνικά"),
    "th": ("Thai", "ไทย"),
    "vi": ("Vietnamese", "Tiếng Việt"),
    "id": ("Indonesian", "Bahasa Indonesia"),
    "ms": ("Malay", "Bahasa Melayu"),
    "bg": ("Bulgarian", "Български"),
    "hr": ("Croatian", "Hrvatski"),
}


class TranslateRequest(BaseModel):
    source_text: str = Field(..., description="Text to translate")
    source_language: Optional[str] = Field("auto", description="Source language code (default: auto-detect)")
    target_language: str = Field(..., description="Target language code")
    context: Optional[str] = Field(None, description="Additional context for the translation (e.g., domain, audience)")


class TranslateBatchRequest(BaseModel):
    texts: list[str] = Field(..., description="List of texts to translate")
    source_language: Optional[str] = Field("auto", description="Source language code (default: auto-detect)")
    target_language: str = Field(..., description="Target language code")
    context: Optional[str] = Field(None, description="Additional context for the translation")


class TranslateResponse(BaseModel):
    translated_text: str = Field(..., description="Translated text")
    source_language: str = Field(..., description="Detected source language")
    target_language: str = Field(..., description="Target language")


class LanguageInfo(BaseModel):
    code: str
    name: str
    native_name: str


class LanguagesResponse(BaseModel):
    languages: list[LanguageInfo] = Field(..., description="List of supported languages")
