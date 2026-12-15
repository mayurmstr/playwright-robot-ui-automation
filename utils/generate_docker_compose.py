#!/usr/bin/env python3
"""Generate docker/docker-compose-<namespace>.yml with one service per suite.

Every *.robot file under tests/**/TestCases/ becomes a service that runs in its
own container, so suites execute in parallel and in isolation. Results are
written to <results_path>/<suite_name>/ on the host via a bind mount.

Example:
  python3 utils/generate_docker_compose.py --namespace local \
      --include_suites '[{"suite_name":"ALL","include_tags":["regression"],"exclude_tags":["wip"]}]'
"""
import argparse
import json
import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

COMPOSE_TEMPLATE = """services:
{services}
networks:
  network_{namespace}:
    driver: bridge
"""

SERVICE_TEMPLATE = """  {service}:
    image: {image}
    container_name: {service}
    environment:
      - ROBOT_OPTIONS={robot_options}
    command: ["{suite_rel_path}", "{env_name}"]
    volumes:
      - {results_path}/{suite_name}:/app/results/{suite_name}
    shm_size: '2gb'
    mem_limit: 4g
    networks:
      - network_{namespace}
"""


def find_suites():
    """Return (suite_name, relative_path) for every .robot file in a TestCases dir."""
    suites = []
    for root, _dirs, files in os.walk(os.path.join(BASE_DIR, "tests")):
        if os.path.basename(root) != "TestCases":
            continue
        for name in sorted(files):
            if name.endswith(".robot"):
                rel = os.path.relpath(os.path.join(root, name), BASE_DIR)
                suites.append((os.path.splitext(name)[0], rel))
    return sorted(suites)


TAG_SETTINGS = ("[Tags]", "Test Tags", "Force Tags", "Default Tags")


def suite_has_any_tag(suite_rel_path, tags):
    """True when a per-test [Tags] line or a suite-level Test Tags setting (used by
    DataDriver suites, whose per-row tags live in the data file) has one of `tags`."""
    if not tags:
        return True
    with open(os.path.join(BASE_DIR, suite_rel_path)) as f:
        for line in f:
            line = line.strip()
            for setting in TAG_SETTINGS:
                if line.startswith(setting) and set(line[len(setting):].split()) & set(tags):
                    return True
    return False


def robot_options(include_tags, exclude_tags):
    return " ".join([f"-i {t}" for t in include_tags] + [f"-e {t}" for t in exclude_tags])


def select_suites(suites, include_json, exclude_suites):
    """Apply the --include_suites rules. A rule named ALL applies to every suite;
    named rules add/override tags for one suite."""
    if not include_json:
        return [(n, p, "") for n, p in suites if n not in exclude_suites]

    rules = {r["suite_name"]: r for r in json.loads(include_json)}
    global_rule = rules.pop("ALL", None)
    selected = []
    for name, path in suites:
        if name in exclude_suites or (global_rule is None and name not in rules):
            continue
        inc, exc = set(), set()
        for rule in (global_rule, rules.get(name)):
            if rule:
                inc.update(rule.get("include_tags", []))
                exc.update(rule.get("exclude_tags", []))
        if not suite_has_any_tag(path, inc):
            print(f"Skipping {name}: no tests tagged {sorted(inc)}")
            continue
        selected.append((name, path, robot_options(sorted(inc), sorted(exc))))
    return selected


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--include_suites", help="JSON list of {suite_name, include_tags, exclude_tags}")
    parser.add_argument("--exclude_suites", nargs="*", default=[], help="Suite names to skip")
    parser.add_argument("--env_name", default="demo", help="Selects tests/Config/common/config_<env_name>.py")
    parser.add_argument("--image", default="rf_playwright:latest", help="Docker image to run")
    parser.add_argument("--namespace", default="local", help="Unique id for this run (used in names)")
    parser.add_argument("--results_path", default=os.path.join(BASE_DIR, "results-merge"),
                        help="Host directory that receives per-suite results")
    args = parser.parse_args()

    selected = select_suites(find_suites(), args.include_suites, args.exclude_suites)
    if not selected:
        print("No suites match the given criteria.")
        return

    results_path = os.path.abspath(args.results_path)
    services = "".join(
        SERVICE_TEMPLATE.format(
            service=f"{name}_{args.namespace}".lower(),
            image=args.image,
            robot_options=opts,
            suite_rel_path=path,
            suite_name=name,
            env_name=args.env_name,
            results_path=results_path,
            namespace=args.namespace,
        )
        for name, path, opts in selected
    )
    out = os.path.join(BASE_DIR, "docker", f"docker-compose-{args.namespace}.yml")
    with open(out, "w") as f:
        f.write(COMPOSE_TEMPLATE.format(services=services, namespace=args.namespace))
    print(f"Wrote {out} with {len(selected)} suite(s):")
    for name, _path, opts in selected:
        print(f"  - {name} {opts}")


if __name__ == "__main__":
    main()
