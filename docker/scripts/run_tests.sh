#!/bin/bash
# Runs a single Robot Framework suite inside the container.
#   $1 = suite path relative to /app (e.g. tests/UI/Login/TestCases/login.robot)
#   $2 = env_name (default: demo)
# ROBOT_OPTIONS (env var) is appended to the robot command, e.g. "-i smoke -e wip".
set -o pipefail

SUITE_NAME=${1:-""}
ENV_NAME=${2:-"demo"}
ROBOT_OPTS="${ROBOT_OPTIONS:-}"

if [ -z "$SUITE_NAME" ]; then
    echo "ERROR: no suite path given"; exit 1
fi

SUITE_PATH="/app/${SUITE_NAME}"
SHORT_NAME=$(basename "$SUITE_NAME" .robot)
OUTPUT_DIR="/app/results/${SHORT_NAME}"
mkdir -p "$OUTPUT_DIR"

if [ ! -f "$SUITE_PATH" ]; then
    echo "ERROR: suite not found: $SUITE_PATH"; exit 1
fi

echo "Suite: $SUITE_PATH | env: $ENV_NAME | options: $ROBOT_OPTS"

# shellcheck disable=SC2086
robot ${ROBOT_OPTS} \
    --variable env_name:"${ENV_NAME}" \
    --reporttitle "UI Automation Report - ${ENV_NAME^^}" \
    --logtitle "UI Automation Log - ${ENV_NAME^^}" \
    --outputdir "${OUTPUT_DIR}" \
    "${SUITE_PATH}"
EXIT_CODE=$?
echo "Robot finished with exit code ${EXIT_CODE}"
exit $EXIT_CODE
