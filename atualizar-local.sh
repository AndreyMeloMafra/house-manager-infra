#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

endpoint="$(docker context inspect --format '{{.Endpoints.docker.Host}}')"
if [[ -z "${DOCKER_CONTEXT:-}" && -n "${DOCKER_HOST:-}" ]]; then
  endpoint="$DOCKER_HOST"
fi

config_dir="$(mktemp -d)"
cleanup() {
  rm -f -- "$config_dir/config.json"
  rmdir -- "$config_dir"
}
trap cleanup EXIT

# Public images can be pulled anonymously. The explicit entry avoids auto-selecting a credential helper.
printf '%s\n' '{"auths":{"https://index.docker.io/v1/":{}}}' > "$config_dir/config.json"
env -u DOCKER_CONTEXT DOCKER_CONFIG="$config_dir" DOCKER_HOST="$endpoint" \
  docker compose up --build -d --force-recreate app

for ((attempt = 0; attempt < 30; attempt++)); do
  if curl --fail --silent --max-time 2 http://127.0.0.1:8081/actuator/health >/dev/null &&
     curl --fail --silent --max-time 2 http://127.0.0.1:8081/ >/dev/null; then
    printf '%s\n' 'House Manager disponível em http://127.0.0.1:8081/'
    exit 0
  fi
  sleep 1
done

printf '%s\n' 'A aplicação não respondeu na porta 8081. Confira docker compose logs app.' >&2
exit 1
