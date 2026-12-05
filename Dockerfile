# Hugging Face Space (Docker SDK). Runs the dashboard on port 7860.
FROM python:3.11-slim

# Spaces run the container as user 1000; the app writes users.json, .secret
# and backend/state/, so it owns its folder.
RUN useradd -m -u 1000 user
WORKDIR /app

# CPU-only PyTorch keeps the image small (no CUDA libraries)
COPY requirements.txt .
RUN pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu \
 && pip install --no-cache-dir -r requirements.txt

COPY --chown=user:user . .
USER user
ENV PYTHONUNBUFFERED=1
WORKDIR /app/backend
EXPOSE 7860
# proxy headers: real https scheme and visitor IP behind the Space's proxy
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "7860", "--proxy-headers", "--forwarded-allow-ips", "*"]
