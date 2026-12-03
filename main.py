from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, HttpUrl
from urllib.parse import urlparse

app = FastAPI(title="ZCLIP API", version="0.1.0")

class AnalyzeRequest(BaseModel):
    url: HttpUrl
    clip_seconds: int = 60
    subtitle_style: str = "Warna-warni"

def is_youtube_url(url: str) -> bool:
    host = (urlparse(url).hostname or "").lower()
    return host == "youtube.com" or host.endswith(".youtube.com") or host == "youtu.be"

@app.get("/")
def root():
    return {"app": "ZCLIP", "status": "backend-ready"}

@app.post("/analyze-link")
def analyze_link(payload: AnalyzeRequest):
    if not is_youtube_url(str(payload.url)):
        raise HTTPException(status_code=400, detail="URL harus berasal dari YouTube.")
    if payload.clip_seconds not in (30, 60, 90):
        raise HTTPException(status_code=400, detail="Durasi klip tidak didukung.")

    # Tahap aman: validasi URL saja. Tidak mengunduh video YouTube.
    # Pipeline AI akan menerima file video yang pengguna punya hak untuk proses.
    return {
        "status": "needs_authorized_video_file",
        "message": (
            "Link YouTube dikenali. Untuk analisis dan pemotongan, "
            "unggah file video yang kamu miliki atau punya izin untuk edit. "
            "Pipeline AI akan diaktifkan pada tahap berikutnya."
        ),
        "clips": []
    }
