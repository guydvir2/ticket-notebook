# Tickets AI in Docker. Code, tickets.db, secret.key and ai.env are NOT in the
# image - the project folder is mounted, so the in-app Update button (git pull +
# restart) keeps working and your data stays where it is.
FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
RUN apt-get update -qq \
 && apt-get install -y -qq --no-install-recommends git ca-certificates \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
CMD ["python", "app.py"]
