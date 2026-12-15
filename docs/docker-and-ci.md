# Docker and CI

## Docker image

`docker/Dockerfile` builds on the official Playwright image, adds a Python
virtual environment with `docker/requirements.txt`, initialises the Browser
library and copies `tests/` in last, so editing a test does not rebuild the
dependency layers.

```bash
docker build -t rf_playwright:latest -f docker/Dockerfile .
```

Inside the container, `docker/scripts/run_tests.sh <suite> <env_name>` runs one
suite and writes results to `/app/results/<suite>/`. Extra Robot options come
from the `ROBOT_OPTIONS` environment variable, for example `-i smoke -e wip`.

## Parallel runs

```bash
python3 utils/generate_docker_compose.py --namespace local \
  --include_suites '[{"suite_name":"ALL","include_tags":["regression"],"exclude_tags":["wip"]}]'
utils/run_in_parallel.sh 4 local
open results-merge/report.html
```

`--include_suites` takes a JSON list of rules. A rule named `ALL` applies to
every suite; named rules add tags for a single suite:

```json
[
  {"suite_name": "ALL", "include_tags": ["regression"], "exclude_tags": []},
  {"suite_name": "checkout", "include_tags": ["smoke"], "exclude_tags": []}
]
```

Suites that contain no test with the included tags are left out of the compose
file. `run_in_parallel.sh` exits non-zero if any container failed, which makes
it usable as a CI gate.

## GitHub Actions

`.github/workflows/robot-tests.yml` installs the dependencies, runs the
`regression` tag on every push and pull request, and uploads `results/` as an
artifact. **Run workflow** in the Actions tab lets you choose another tag.

## Jenkins

```groovy
sh 'docker build -t rf_playwright:${BUILD_NUMBER} -f docker/Dockerfile .'
sh 'python3 utils/generate_docker_compose.py --namespace b${BUILD_NUMBER} --image rf_playwright:${BUILD_NUMBER} --include_suites \'[{"suite_name":"ALL","include_tags":["regression"],"exclude_tags":[]}]\''
sh 'utils/run_in_parallel.sh 4 b${BUILD_NUMBER}'
robot outputPath: 'results-merge'
```
