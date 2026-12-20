# syntax=docker/dockerfile:1
FROM python:3.14-slim@sha256:22eafb370920ad8b429e0aec3fff433e0669968519f5d60469d83729c138b28b

# Upgrade zlib1g to the Debian security-fixed package.
RUN apt-get update \
    && apt-get install -y --no-install-recommends --only-upgrade zlib1g


WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get -o Acquire::Retries=0 update \
    && apt-get -o Acquire::Retries=0 install -y --no-install-recommends --only-upgrade \
       apt \
       libapt-pkg7.0 \
       gzip \
       libpcre2-8-0 \
       libsqlite3-0 \
       perl-base \
       libzstd1 \
       libssl3t64 openssl openssl-provider-legacy libc-bin libc6 login.defs passwd \
    && for package in libc-bin libc6; do \
         dpkg --compare-versions "$(dpkg-query -W -f='${Version}' "$package")" ge 2.41-12+deb13u6 || exit 1; \
       done \
    && for package in login.defs passwd; do \
         dpkg --compare-versions "$(dpkg-query -W -f='${Version}' "$package")" ge 1:4.17.5-0+deb13u1 || exit 1; \
       done \
    && for package in libssl3t64 openssl openssl-provider-legacy; do \
         dpkg --compare-versions "$(dpkg-query -W -f='${Version}' "$package")" ge 3.5.10-1~deb13u1 || exit 1; \
       done \
    && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' apt)" ge 3.0.4 \
    && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' libapt-pkg7.0)" ge 3.0.4 \
    && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' libzstd1)" ge 1.5.7+dfsg-1+deb13u1

COPY requirements.txt .

RUN python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip check \
    && python -m pip uninstall --yes pip

COPY app.py .
COPY opsboard ./opsboard
COPY templates ./templates
COPY static ./static

EXPOSE 8000

USER 10001:10001

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000", "--no-access-log", "--no-server-header", "--no-proxy-headers"]
