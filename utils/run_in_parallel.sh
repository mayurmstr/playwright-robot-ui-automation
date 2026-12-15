#!/usr/bin/env bash
# Runs the services of a generated compose file in batches and merges the reports.
#
# Usage: utils/run_in_parallel.sh [max_concurrent] [namespace] [results_dir]
#   max_concurrent  containers running at the same time (default 2)
#   namespace       must match the --namespace given to generate_docker_compose.py (default local)
#   results_dir     must match --results_path (default ./results-merge)
set -uo pipefail

MAX_CONCURRENT=${1:-2}
NAMESPACE=${2:-local}
RESULT_DIR=${3:-"$(pwd)/results-merge"}
COMPOSE_FILE="docker/docker-compose-${NAMESPACE}.yml"

if [ ! -f "$COMPOSE_FILE" ]; then
  echo "ERROR: $COMPOSE_FILE not found. Run utils/generate_docker_compose.py --namespace ${NAMESPACE} first."
  exit 1
fi

COMPOSE="docker compose"
$COMPOSE version >/dev/null 2>&1 || COMPOSE="docker-compose"

mkdir -p "$RESULT_DIR"
SERVICES=()
while IFS= read -r svc; do SERVICES+=("$svc"); done < <($COMPOSE -f "$COMPOSE_FILE" config --services)
echo "Running ${#SERVICES[@]} suite(s), ${MAX_CONCURRENT} at a time"

FAILED=0
for ((i = 0; i < ${#SERVICES[@]}; i += MAX_CONCURRENT)); do
  BATCH=("${SERVICES[@]:i:MAX_CONCURRENT}")
  echo "=== Batch: ${BATCH[*]}"
  $COMPOSE -f "$COMPOSE_FILE" up --no-color "${BATCH[@]}" >/dev/null 2>&1 &
  wait $!
  for svc in "${BATCH[@]}"; do
    code=$(docker inspect -f '{{.State.ExitCode}}' "$svc" 2>/dev/null || echo 1)
    echo "    $svc exited with $code"
    [ "$code" != "0" ] && FAILED=1
  done
done

$COMPOSE -f "$COMPOSE_FILE" down --remove-orphans >/dev/null 2>&1

OUTPUTS=$(find "$RESULT_DIR" -mindepth 2 -name output.xml | sort)
if [ -n "$OUTPUTS" ]; then
  echo "Merging reports into $RESULT_DIR"
  # shellcheck disable=SC2086
  rebot --name "UI Automation" --outputdir "$RESULT_DIR" --output output.xml $OUTPUTS || true
else
  echo "WARNING: no output.xml files found under $RESULT_DIR"
  FAILED=1
fi

exit $FAILED
