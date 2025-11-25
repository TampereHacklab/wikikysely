#!/usr/bin/env bash
# -*- mode: Shell-script; sh_shell: "bash"; -*-

set -e
echo "applying database migration"
python manage.py migrate
echo "starting the deployment server"
python manage.py runserver 0.0.0.0:8000
