FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV PIP_DISABLE_PIP_VERSION_CHECK=1
ENV PIP_NO_CACHE_DIR=1
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    make \
    python3 \
    python3-venv \
    python3-pip \
    zip \
    graphviz \
    nml \
    grfcodec \
    sudo \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:${PATH}"

COPY requirements.txt /tmp/requirements.txt
RUN python3 -m pip install -r /tmp/requirements.txt

RUN printf '%s\n' '#!/bin/sh' \
    'set -eu' \
    'if [ -z "${SRC_REPO:-}" ]; then' \
    '  echo "SRC_REPO is required"' \
    '  exit 1' \
    'fi' \
    'mkdir -p /work/dist/generated' \
    'rm -rf /work/source' \
    'git clone --depth 1 "${SRC_REPO}" /work/source' \
    'cd /work/source' \
    'if [ "$#" -eq 0 ]; then' \
    '  set --' \
    'fi' \
    'if [ "$#" -eq 0 ]; then' \
    '  make > /work/dist/build.log 2>&1' \
    'else' \
    '  make "$@" > /work/dist/build.log 2>&1' \
    'fi' \
    'status=$?' \
    'find /work/source -maxdepth 1 -type f \( -name "*.tar" -o -name "*.zip" -o -name "*.check.md5" \) -exec cp -f {} /work/dist/ \;' \
    'if [ -d /work/source/generated ]; then cp -r /work/source/generated/. /work/dist/generated/; fi' \
    'exit $status' \
    > /usr/local/bin/build-firs \
    && chmod +x /usr/local/bin/build-firs

WORKDIR /work

ENTRYPOINT ["/usr/local/bin/build-firs"]
CMD []
