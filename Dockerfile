# Stage 1: Frontend build
FROM node:22-slim AS frontend-build
WORKDIR /app/frontend
COPY core/frontend/package.json core/frontend/package-lock.json* ./
RUN npm ci || npm install
COPY core/frontend/ ./
# Overlay instance frontend
COPY frontend/src/ ./src/
RUN npm run build

# Stage 2: Python backend
FROM python:3.12-slim AS backend
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    gnupg2 \
    apt-transport-https \
    && curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor -o /usr/share/keyrings/microsoft-prod.gpg \
    && echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft-prod.gpg] https://packages.microsoft.com/debian/12/prod bookworm main" > /etc/apt/sources.list.d/mssql-release.list \
    && apt-get update \
    && ACCEPT_EULA=Y apt-get install -y --no-install-recommends \
    msodbcsql17 \
    unixodbc-dev \
    && rm -rf /var/lib/apt/lists/*

RUN pip install poetry
ENV POETRY_VIRTUALENVS_CREATE=false

WORKDIR /app
COPY core/pyproject.toml core/poetry.lock* ./
RUN poetry install --only main --no-interaction

# Core backend
COPY core/toolbox/ ./toolbox/
COPY core/alembic.ini ./

# Overlay instance modules
COPY toolbox/modules/ ./toolbox/modules/

COPY --from=frontend-build /app/frontend/dist ./frontend/dist.build

ENV PYTHONPATH=/app
ENV LANG=C.UTF-8 LC_ALL=C.UTF-8
EXPOSE 8000
CMD ["sh", "-c", "cp -r ./frontend/dist.build/* ./frontend/dist/ && alembic upgrade head && uvicorn toolbox.main:app --host 0.0.0.0 --port 8000"]
