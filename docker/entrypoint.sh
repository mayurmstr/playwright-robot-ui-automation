#!/bin/bash
# Arguments forwarded from docker-compose `command`:
#   $1 = path of the .robot suite (relative to /app)
#   $2 = env_name (selects tests/Config/common/config_<env_name>.py)
exec /app/run_tests.sh "$@"
