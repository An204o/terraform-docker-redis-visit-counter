FROM python:3.12-slim
WORKDIR /srv
# extra-ca.crt is optional (gitignored); the glob lets COPY succeed when absent.
COPY requirements.txt extra-ca.cr[t] ./
RUN if [ -f extra-ca.crt ]; then export PIP_CERT=/srv/extra-ca.crt; fi; \
    pip install --no-cache-dir -r requirements.txt
COPY app.py .
RUN useradd --system --uid 10001 appuser
USER appuser
EXPOSE 5000
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "app:app"]
