# Backend (FastAPI) image for Render.
# WeasyPrint and python-magic need system libraries that Render's native
# Python environment cannot install, so the backend deploys as a Docker service.
FROM python:3.11-slim

# System deps: WeasyPrint (cairo/pango/gdk-pixbuf/ffi) + libmagic for python-magic
RUN apt-get update && apt-get install -y --no-install-recommends \
    libcairo2 \
    libpango-1.0-0 \
    libpangoft2-1.0-0 \
    libgdk-pixbuf-2.0-0 \
    libffi-dev \
    libmagic1 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# spaCy model used by the backend at startup
RUN python -m spacy download en_core_web_md

COPY . .

# Render injects $PORT; the container must bind to it
CMD ["sh", "-c", "uvicorn backend.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
