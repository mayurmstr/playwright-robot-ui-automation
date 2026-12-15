# Playwright base image with Node.js and browser system dependencies pre-installed
FROM mcr.microsoft.com/playwright:v1.50.0-noble

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 python3-pip python3-venv locales tzdata \
    && rm -rf /var/lib/apt/lists/* \
    && locale-gen en_US.UTF-8

ENV LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 TZ=UTC

# Isolated Python environment
RUN python3 -m venv /venv
ENV PATH="/venv/bin:$PATH"

WORKDIR /app

COPY docker/requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r /app/requirements.txt \
    && rfbrowser init chromium

COPY docker/entrypoint.sh /app/entrypoint.sh
COPY docker/scripts/run_tests.sh /app/run_tests.sh
RUN chmod +x /app/entrypoint.sh /app/run_tests.sh

# Copy tests last so editing a test does not invalidate the dependency layers.
COPY tests/ /app/tests/

ENV PYTHONPATH="/app/tests"

ENTRYPOINT ["/app/entrypoint.sh"]
