# ---- Frontend build (Vite + Svelte) ----
FROM node:20-bookworm-slim AS frontend
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY vite.config.js .babelrc ./
COPY static/src ./static/src
RUN npm run build

# ---- Django runtime ----
FROM python:3.11-slim
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    DEBUG=false \
    ALLOWED_HOSTS=www.kaosnet.org,kaosnet.org,localhost,127.0.0.1 \
    CSRF_TRUSTED_ORIGINS=https://www.kaosnet.org,https://kaosnet.org

WORKDIR /app

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY . .
COPY --from=frontend /app/static/dist ./static/dist

RUN python manage.py collectstatic --noinput

EXPOSE 3000

CMD ["sh", "-c", "python manage.py migrate --noinput && exec gunicorn django_inertia_svelte.wsgi:application --bind 0.0.0.0:${PORT:-3000} --workers 2 --access-logfile -"]
