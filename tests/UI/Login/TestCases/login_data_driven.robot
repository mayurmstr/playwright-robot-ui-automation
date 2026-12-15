*** Settings ***
Documentation     Data-driven login matrix. DataDriver turns every row of
...               TestData/login_matrix.csv into its own test case, named and tagged by
...               the row; the template test below is only the blueprint. Passwords and
...               expected messages are ${variables} resolved from the config and
...               Variables files, so the CSV holds no secrets.
Library           DataDriver    file=../TestData/login_matrix.csv    dialect=excel    encoding=utf_8
Resource          ../../../Helper/loader.robot
Resource          ../Keywords/login_keywords.robot
Variables         ../Locators/login_locators.py
Variables         ../Variables/login_variables.py

Suite Setup       Open Configured Browser
Suite Teardown    Close Application
Test Setup        Go To Login Page
Test Teardown     Run Keyword If Test Failed    Take Screenshot
Test Template     Login Matrix Row
Test Tags         login    regression    data_driven


*** Test Cases ***
Test Case 00: Verify login outcome for ${username}    Default    UserData    error    message


*** Keywords ***
Login Matrix Row
    [Documentation]    DataDriver requires the template keyword to live in the suite file;
    ...                this delegates to the reusable module keyword.
    [Arguments]    ${username}    ${password}    ${expected_outcome}    ${expected_message}
    Login Should Result In    ${username}    ${password}    ${expected_outcome}    ${expected_message}
