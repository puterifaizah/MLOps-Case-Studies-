# Container for the Streamlit web app.
# Build from the project root: docker build -f docker/Dockerfile.app -t mlops-app .
FROM python:3.11-slim

WORKDIR /app
ENV PYTHONUNBUFFERED=1

# Copy requirements first. Docker reuses this slow step until the file changes.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY mlops_lab ./mlops_lab
COPY models ./models
COPY data ./data
COPY views ./views
COPY .streamlit ./.streamlit
COPY Home.py .

# Run as a normal user: safer than root if the service is ever attacked.
RUN useradd --create-home student
USER student

EXPOSE 8501
# Docker calls this address to check that the service is really working.
HEALTHCHECK --interval=10s --timeout=5s --start-period=20s --retries=5 \
  CMD python -c "import os, urllib.request as u; u.urlopen(f'http://localhost:{os.getenv(\"PORT\", \"8501\")}/_stcore/health')"

# Render sets PORT. On your own machine the default is 8501.
CMD ["sh", "-c", "exec streamlit run Home.py --server.address=0.0.0.0 --server.port=${PORT:-8501} --server.headless=true"]
