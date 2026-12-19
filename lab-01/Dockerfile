FROM python:3.12-slim AS build

WORKDIR /build

RUN python -m venv /opt/venv

COPY requirements.txt .

RUN /opt/venv/bin/pip install --no-cache-dir -r requirements.txt

FROM python:3.12-slim

COPY --from=build /opt/venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"
ENV PORT=8080
ENV COUNTER_FILE=/data/visits.txt

RUN useradd --create-home --uid 6767 app
RUN mkdir -p /data && chown app:app /data

WORKDIR /app

COPY app.py .

USER app

EXPOSE 8080

CMD ["python", "app.py"]