from fastapi import FastAPI, HTTPException
from fastapi.openapi.utils import get_openapi
from schemas import TranslateRequest, TranslateBatchRequest, TranslateResponse, LanguageInfo, LanguagesResponse, LANGUAGE_NAMES
from translator import translate_text
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(
    title="Translation API",
    description="LLM-powered translation service with support for 30+ languages. Configure your OpenAI API key and model in the .env file.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


def custom_openapi():
    if app.openapi_schema:
        return app.openapi_schema

    openapi_schema = get_openapi(
        title=app.title,
        version=app.version,
        description=app.description,
        routes=app.routes,
    )

    openapi_schema["tags"] = [
        {"name": "health", "description": "Health check endpoints"},
        {"name": "languages", "description": "Language support and configuration"},
        {"name": "translation", "description": "Text translation endpoints powered by OpenAI LLM"},
    ]

    openapi_schema["paths"]["/"]["get"]["responses"]["200"] = {
        "description": "Service health status",
        "content": {"application/json": {"example": {"status": "ok"}}},
    }

    openapi_schema["paths"]["/languages"]["get"]["tags"] = ["languages"]
    openapi_schema["paths"]["/languages"]["get"]["responses"]["200"] = {
        "description": "List of supported languages with codes and names",
        "content": {
            "application/json": {
                "example": {
                    "languages": [
                        {"code": "en", "name": "English", "native_name": "English"},
                        {"code": "es", "name": "Spanish", "native_name": "Español"},
                    ]
                }
            }
        },
    }

    openapi_schema["paths"]["/translate"]["post"]["tags"] = ["translation"]
    openapi_schema["paths"]["/translate"]["post"]["requestBody"] = {
        "content": {
            "application/json": {
                "example": {
                    "source_text": "Hello, how are you?",
                    "source_language": "auto",
                    "target_language": "es",
                    "context": "Casual greeting between friends"
                }
            }
        }
    }
    openapi_schema["paths"]["/translate"]["post"]["responses"]["200"] = {
        "description": "Translated text with detected source language",
        "content": {
            "application/json": {
                "example": {
                    "translated_text": "Hola, ¿cómo estás?",
                    "source_language": "en",
                    "target_language": "es"
                }
            }
        },
    }
    openapi_schema["paths"]["/translate"]["post"]["responses"]["422"] = {
        "description": "Validation error - unsupported language or missing fields",
    }

    openapi_schema["paths"]["/translate/batch"]["post"]["tags"] = ["translation"]
    openapi_schema["paths"]["/translate/batch"]["post"]["requestBody"] = {
        "content": {
            "application/json": {
                "example": {
                    "texts": ["Hello", "Goodbye", "Thank you"],
                    "source_language": "en",
                    "target_language": "ja",
                    "context": "Common phrases"
                }
            }
        }
    }
    openapi_schema["paths"]["/translate/batch"]["post"]["responses"]["200"] = {
        "description": "List of translated texts",
        "content": {
            "application/json": {
                "example": [
                    {"translated_text": "こんにちは", "source_language": "en", "target_language": "ja"},
                    {"translated_text": "さようなら", "source_language": "en", "target_language": "ja"},
                    {"translated_text": "ありがとう", "source_language": "en", "target_language": "ja"},
                ]
            }
        },
    }
    openapi_schema["paths"]["/translate/batch"]["post"]["responses"]["422"] = {
        "description": "Validation error - unsupported language or missing fields",
    }

    app.openapi_schema = openapi_schema
    return app.openapi_schema


app.openapi = custom_openapi


@app.get("/")
async def health():
    return {"status": "ok"}


@app.get("/languages", response_model=LanguagesResponse)
async def list_languages():
    languages = [
        LanguageInfo(code=code, name=name, native_name=native)
        for code, (name, native) in LANGUAGE_NAMES.items()
    ]
    return LanguagesResponse(languages=languages)


@app.post("/translate", response_model=TranslateResponse)
async def translate(request: TranslateRequest):
    if request.source_language != "auto" and request.source_language not in LANGUAGE_NAMES:
        raise HTTPException(status_code=400, detail=f"Unsupported source language: {request.source_language}")
    if request.target_language not in LANGUAGE_NAMES:
        raise HTTPException(status_code=400, detail=f"Unsupported target language: {request.target_language}")

    try:
        translated, detected = translate_text(
            text=request.source_text,
            source_language=request.source_language,
            target_language=request.target_language,
            context=request.context,
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Translation failed: {str(e)}")

    return TranslateResponse(
        translated_text=translated,
        source_language=detected,
        target_language=request.target_language,
    )


@app.post("/translate/batch", response_model=list[TranslateResponse])
async def translate_batch(request: TranslateBatchRequest):
    if request.source_language != "auto" and request.source_language not in LANGUAGE_NAMES:
        raise HTTPException(status_code=400, detail=f"Unsupported source language: {request.source_language}")
    if request.target_language not in LANGUAGE_NAMES:
        raise HTTPException(status_code=400, detail=f"Unsupported target language: {request.target_language}")

    results = []
    for text in request.texts:
        try:
            translated, detected = translate_text(
                text=text,
                source_language=request.source_language,
                target_language=request.target_language,
                context=request.context,
            )
            results.append(TranslateResponse(
                translated_text=translated,
                source_language=detected,
                target_language=request.target_language,
            ))
        except Exception as e:
            results.append(TranslateResponse(
                translated_text=f"[Error: {str(e)}]",
                source_language=request.source_language or "auto",
                target_language=request.target_language,
            ))

    return results
