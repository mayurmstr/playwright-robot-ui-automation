"""Global defaults. Loaded first by tests/Helper/loader.robot; values in
config_<env_name>.py (loaded second) override anything defined here."""

# One of: Chrome, headlessChrome, Firefox, headlessFirefox
browser = "headlessChrome"

# Default wait used by the Wait-and-* wrappers and the Browser library timeout
configurable_wait_time = "30s"

# Slow-motion delay applied to headed browsers (handy when watching a run)
slow_mo = "100ms"

# Environment selected when --variable env_name:<name> is not passed
env_name = "demo"
