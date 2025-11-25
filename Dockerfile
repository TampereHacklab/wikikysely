FROM python:3.11-slim-trixie
# The variable DEV_SERVER is at the end of the file! Ensure it is correctly set

# Bytecode building provides no performance benefit for a lingering process
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# create user with explicit UID. Needed for db-permissions
RUN groupadd -g 1000 django && useradd -u 1000 -g django django
WORKDIR /app

RUN apt-get update && apt-get install -y \
    sqlite3 \
    gettext \
 && rm -rf /var/lib/apt/lists/*

# install requirements early
COPY  ./requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY . /app/
RUN mkdir /app/data
RUN chown -R django:django /app/data
RUN chmod o+x /app/entrypoint.sh

# create the translation files
ENV SQLITE_DB_PATH=/app/data/db.sqlite3
RUN python manage.py compilemessages
# switch users and set the db-location as env variable
USER django
ENV SQLITE_DB_PATH=/app/data/db.sqlite3 \
    DEV_SERVER=1

EXPOSE 8000

# entry-point handles rest of the initialisation. TODO
ENTRYPOINT ["/app/entrypoint.sh"]
