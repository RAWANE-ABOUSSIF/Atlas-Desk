import os
from pathlib import Path

from dotenv import dotenv_values, load_dotenv

BASE_DIR = Path(__file__).resolve().parent
load_dotenv(BASE_DIR / ".env")

if os.name == "nt":
    LOCAL_DATA = Path(os.environ.get("LOCALAPPDATA") or Path.home() / "AppData" / "Local") / "Atlas Desk"
else:
    LOCAL_DATA = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local" / "share") / "atlas-desk"


def setting(name: str, default: str = "") -> str:
    return os.getenv(name, "").strip() or default


def gemini_key() -> str:
    local_key = setting("GEMINI_API_KEY")
    source = setting("GEMINI_ENV_FILE")
    if local_key or not source or not Path(source).is_file():
        return local_key
    # Share only the provider key, leaving all Supabase settings local to this copy.
    return (dotenv_values(Path(source)).get("GEMINI_API_KEY") or "").strip()


OLLAMA_BASE_URL = setting("OLLAMA_BASE_URL", "http://localhost:11434").rstrip("/")
OLLAMA_MODEL = setting("OLLAMA_MODEL", "llama3.2")
EMBEDDING_MODEL = setting("EMBEDDING_MODEL", "embeddinggemma")
GEMINI_API_KEY = gemini_key()
GEMINI_MODEL = setting("GEMINI_MODEL", "gemini-3.6-flash")
GEMINI_VISION_MODEL = setting("GEMINI_VISION_MODEL", "gemini-3.5-flash-lite")
GEMINI_LITE_MODEL = setting("GEMINI_LITE_MODEL", "gemini-3.5-flash-lite")
SUPABASE_URL = setting("SUPABASE_URL").rstrip("/")
SUPABASE_PUBLISHABLE_KEY = setting("SUPABASE_PUBLISHABLE_KEY", setting("SUPABASE_ANON_KEY"))
BACKEND_PORT = int(setting("BACKEND_PORT", "8081"))
BACKEND_HOST = setting("BACKEND_HOST", "127.0.0.1")
STORAGE = Path(setting("DOCUMENT_STORAGE", str(LOCAL_DATA / "private_documents")))
CHROMA_PATH = Path(setting("CHROMA_PATH", str(LOCAL_DATA / "chroma_data")))
MAX_FILE_SIZE = 20 * 1024 * 1024
MAX_PAGES = 100
WEB_ORIGINS = setting("WEB_ORIGINS", "http://localhost:5174,http://127.0.0.1:5174").split(",")
