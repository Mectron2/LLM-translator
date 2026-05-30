from fastapi import FastAPI, HTTPException
from schemas import TranslateRequest, TranslateBatchRequest, TranslateResponse, LanguageInfo, LanguagesResponse, LANGUAGE_NAMES
from translator import translate_text

app = FastAPI(title="Translation API", description="LLM-powered translation service")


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
