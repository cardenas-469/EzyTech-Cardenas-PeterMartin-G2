#!/usr/bin/env bash
# Render build script: install dependencies, collect static files, apply
# migrations to the hosted PostgreSQL database.
set -o errexit

pip install -r requirements.txt

python manage.py collectstatic --noinput
python manage.py migrate --noinput
