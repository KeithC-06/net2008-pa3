FROM python:3.12-slim-bookworm
WORKDIR /app
RUN useradd --create-home --uid 10001 appuser \
    && mkdir /out \
    && chown appuser:appuser /out
COPY logsum.py .
USER appuser
ENTRYPOINT ["python", "logsum.py"]
