# python image
FROM python:3.13-slim

# no .pyc files and show the logs right away
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /code

# install the dependencies first
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# only copy the code (not .env or keys)
COPY app ./app

# don't run as root
RUN useradd --create-home api
USER api

EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
