# The image pull request builds run in (see README.md in this folder).
FROM composer:2.9@sha256:b09bccd91a78fe8a9ab4b33d707b862e8fe54fec17782e32683ad2a69c46867d AS composer
FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd
# Ubuntu's PHP is 8.5: within the range the plugin supports.
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends php-cli php-xml php-mbstring php-curl php-zip git unzip zip rsync jq npm ca-certificates curl && rm -rf /var/lib/apt/lists/*
RUN npm install -g git-cliff@2.14.2
COPY --from=composer /usr/bin/composer /usr/local/bin/composer
# A new volume mounted on /cache takes over this owner.
RUN useradd -m ci && mkdir -p /cache /work && chown ci:ci /cache /work
USER ci
ENV COMPOSER_CACHE_DIR=/cache/composer
WORKDIR /work
