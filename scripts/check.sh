#!/usr/bin/env bash
# Checks every app of the store: the manifest version is the image tag, the app
# id carries the store id, and the pinned image exists for amd64 and arm64.
set -euo pipefail
cd "$(dirname "$0")/.."
store=$(sed -n 's/^id: *"\(.*\)".*/\1/p' umbrel-app-store.yml)
for manifest in */umbrel-app.yml; do
  app=${manifest%/umbrel-app.yml}
  id=$(sed -n 's/^id: *//p' "$manifest")
  version=$(sed -n 's/^version: *"\(.*\)"/\1/p' "$manifest")
  image=$(sed -n 's/^ *image: *//p' "$app/docker-compose.yml")
  [[ $id == "$app" && ( $id == "$store" || $id == "$store"-* ) ]] || { echo "$app: id '$id' must be the folder name and be '$store' or start with '$store-'"; exit 1; }
  [[ $image == *":$version@sha256:"* ]] || { echo "$app: version $version is not the pinned image tag ($image)"; exit 1; }
  grep -q "APP_HOST: ${id}_" "$app/docker-compose.yml" || { echo "$app: APP_HOST must start with ${id}_"; exit 1; }
  platforms=$(docker buildx imagetools inspect "$image" | grep Platform)
  for arch in linux/amd64 linux/arm64; do
    grep -q "$arch" <<<"$platforms" || { echo "$app: $image has no $arch build"; exit 1; }
  done
  echo "$app $version: ok"
done
