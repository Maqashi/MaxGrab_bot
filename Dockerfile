FROM python:3.11-slim-bookworm

# Copy official Node.js 22 LTS binary (matching bookworm glibc, required >=20 by yt-dlp EJS)
COPY --from=node:22-bookworm-slim /usr/local/bin/node /usr/local/bin/node

# Install FFmpeg and certificates
RUN apt-get update && \
    apt-get install -y --no-install-recommends ffmpeg ca-certificates && \
    rm -rf /var/lib/apt/lists/* && \
    node --version

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

COPY bot.py .

# Create writable data dir
RUN chmod -R 777 /app

# Keep a modest heap limit while leaving enough room for YouTube's EJS challenge
# scripts on VPS instances. A 96 MB cap caused Node to abort with heap OOM.
ENV NODE_OPTIONS="--max-old-space-size=512"
ENV PORT=7860
EXPOSE 7860

CMD ["python", "bot.py"]
