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
file. Tags are read from per-test `[Tags]` lines and from suite-level
`Test Tags`, which is how the DataDriver login matrix is selected. `run_in_parallel.sh` exits non-zero if any container failed, which makes
it usable as a CI gate.

## GitHub Actions

`.github/workflows/robot-tests.yml` runs four jobs:

1. **`lint`**: installs Robocop and runs `robocop check tests`. Any finding fails
   the job.
2. **`test`**: installs `requirements.txt`, runs the `regression` tag across the
   UI, API and DataDriver suites with the Allure listener, and uploads two
   artifacts: `robot-results` (Robot reports and screenshots) and
   `allure-results` (raw Allure data).
3. **`allure-report`** (pushes to `main` only, also when tests failed):
   downloads `allure-results`, generates the HTML report with
   `npx allure-commandline` on Java 21, and uploads it with
   `actions/upload-pages-artifact`.
4. **`deploy-pages`**: deploys that artifact with `actions/deploy-pages`. Only
   this job gets `pages: write` and `id-token: write`; the workflow default is
   `contents: read`.

The report is served at
https://mayurmstr.github.io/playwright-robot-ui-automation/. Before the first
deployment, enable Pages under **Settings → Pages → Source: GitHub Actions**.
Each deployment replaces the previous report; Allure history and trends are not
carried over between runs.

**Run workflow** in the Actions tab lets you choose another tag. All actions are
pinned to their current major versions, which run on Node 24.

## Jenkins

```groovy
sh 'docker build -t rf_playwright:${BUILD_NUMBER} -f docker/Dockerfile .'
sh 'python3 utils/generate_docker_compose.py --namespace b${BUILD_NUMBER} --image rf_playwright:${BUILD_NUMBER} --include_suites \'[{"suite_name":"ALL","include_tags":["regression"],"exclude_tags":[]}]\''
sh 'utils/run_in_parallel.sh 4 b${BUILD_NUMBER}'
robot outputPath: 'results-merge'
```

## What the image contains

`docker/requirements.txt` holds the runtime dependencies only: Robot Framework,
the Browser library, RequestsLibrary, DependencyLibrary, DataDriver, pabot,
`allure-robotframework` and `jsonschema`. Robocop is a development tool and is
installed from the top-level `requirements.txt` instead.
