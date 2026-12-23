#!/usr/bin/env bash
# Builds the Lambda package in infra/.build: app.py, lambda_handler.py, assets/
# and the dependencies, installed for Lambda's Python 3.13 on arm64. Needs uv.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf infra/.build
mkdir -p infra/.build
uv pip install --quiet --target infra/.build \
  --python-platform aarch64-manylinux2014 --python-version 3.13 \
  --only-binary :all: -r infra/requirements-lambda.txt
cp app.py lambda_handler.py infra/.build/
cp -R assets infra/.build/assets
