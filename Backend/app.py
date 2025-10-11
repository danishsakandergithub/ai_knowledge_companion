from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from models.huggingface import summarize_with_hf  # import your Hugging Face summarizer

app = FastAPI(title="Summarization Backend", version="1.0")

# Allow CORS so Flutter can call the backend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # replace with your Flutter app domain in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Health check
@app.get("/")
async def root():
    return {"message": "Summarization backend is running 🚀"}

# Summarization endpoint
@app.post("/summarize")
async def summarize(request: Request):
    data = await request.json()
    text = data.get("text", "")

    if not text.strip():
        return {"error": "No text provided to summarize."}

    summary = summarize_with_hf(text)  # call your HF model function
    return {"summary": summary}
