*** Settings ***
Documentation     Central loader imported by every test suite.
...               Loads libraries, default config, the environment-specific config
...               (selected with --variable env_name:<name>) and the shared keywords.
Library           Browser    auto_closing_level=SUITE
Library           String
Library           DateTime
Library           OperatingSystem
Library           Collections
Library           DependencyLibrary
Library           ../Common/Lib/common_lib.py
Variables         ../Config/common/config_prop.py
Variables         ../Config/common/config_${env_name}.py
Resource          logger.robot
Resource          browser.robot
Resource          ../Common/Keywords/common_keywords.robot
