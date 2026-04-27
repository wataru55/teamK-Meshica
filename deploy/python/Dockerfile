# syntax=docker/dockerfile:1

# Build stage
FROM python:3.12-slim AS builder

# Install system dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    build-essential \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

WORKDIR /build

# Copy pyproject.toml and lock file first for better caching
COPY ml/match-maker/pyproject.toml ml/match-maker/uv.lock* ./

# Install dependencies using uv
RUN uv sync --frozen --no-dev --no-install-project

# Copy source code
COPY ml/match-maker/ ./

# Install the project
RUN uv sync --frozen --no-dev

# Final stage
FROM python:3.12-slim

# Install runtime dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN useradd -m -u 1000 -s /bin/bash appuser

WORKDIR /app

# Copy installed packages and source from builder
COPY --from=builder /build/.venv /app/.venv
COPY --from=builder /build/src /app/src

# Build-time release identifier consumed by sentry_observer at startup.
# CD は `match-maker@<git short sha>` を渡す。ローカル build の既定値は "unknown"。
ARG SENTRY_RELEASE=unknown

# Set environment variables
ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONPATH="/app/src:/app/src/generated" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    SENTRY_RELEASE=${SENTRY_RELEASE}

# Change ownership to non-root user
RUN chown -R appuser:appuser /app

USER appuser

# Expose gRPC port
EXPOSE 50051

# Health check (adjust based on your implementation)
# HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
#   CMD python -c "import grpc; channel = grpc.insecure_channel('localhost:50051'); channel.close()"

ENTRYPOINT ["python", "-m", "src.server"]
