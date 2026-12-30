#!/bin/sh
set -e

DATA_DIR="${OK_DATA_DIR:-/openknowledge}"

# Ensure HOME points to a writable directory when running as a non-root UID (e.g., 1000:1000)
if [ -z "$HOME" ] || [ "$HOME" = "/" ] || [ ! -w "$HOME" ]; then
  export HOME=/tmp
fi

mkdir -p "$DATA_DIR"
cd "$DATA_DIR"

# 1. Initialize the OpenKnowledge vault if .ok does not exist yet
if [ ! -d ".ok" ]; then
  echo "Initializing new OpenKnowledge vault in $DATA_DIR..."
  openknowledge init
fi

# 2. Clean up any stale lock files left behind by an unclean container stop
find .ok -maxdepth 2 -name "*.lock" -delete 2>/dev/null || true

# 3. Mark the mounted vault as a safe Git directory & configure local Git identity
if [ -d ".git" ]; then
  git config --global --add safe.directory "$DATA_DIR"

  if [ -n "$GIT_USER_NAME" ]; then
    git config user.name "$GIT_USER_NAME"
  else
    git config user.name >/dev/null 2>&1 || git config user.name "OpenKnowledge"
  fi

  if [ -n "$GIT_USER_EMAIL" ]; then
    git config user.email "$GIT_USER_EMAIL"
  else
    git config user.email >/dev/null 2>&1 || git config user.email "openknowledge@localhost"
  fi
fi

# 4. Run in the foreground with 'exec' so PID 1 receives Docker stop signals directly
echo "Starting OpenKnowledge in $DATA_DIR on ${OK_BIND:-0.0.0.0}:${PORT:-8080}..."
exec openknowledge start --port "${PORT:-8080}"
