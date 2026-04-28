#!/usr/bin/env bash
set -e

PORT="${PORT:-8000}"

if [ ! -f "index.html" ]; then
  echo "❌ index.html not found. Run npm run build first."
  exit 1
fi

echo "🌐 Starting local server at http://localhost:$PORT"
echo "Press Ctrl+C to stop"

open "http://localhost:$PORT"

python3 -m http.server "$PORT"