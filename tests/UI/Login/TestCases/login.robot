*** Settings ***
Documentation     Login and logout scenarios.
Resource          ../../../Helper/loader.robot
Resource          ../Keywords/login_keywords.robot
Variables         ../Locators/login_locators.py
Variables         ../Variables/login_variables.py

Suite Setup       Open Configured Browser
Suite Teardown    Close Application
Test Setup        Go To Login Page
Test Teardown     Run Keyword If Test Failed    Take Screenshot


*** Test Cases ***
Test Case 01: Verify login with valid credentials
    [Tags]    login    regression    smoke    p1    DEMO-101
    Login To Application
    Verify Page Title    Products
    Wait For Elements State    ${app_logo}    visible
    Logout From Application

Test Case 02: Verify locked out user cannot login
    [Tags]    login    regression    p1    DEMO-102
    Login To Application    ${locked_out_username}    ${login_password}
    Verify Login Error Message    ${err_locked_out}

Test Case 03: Verify login fails with an invalid password
    [Tags]    login    regression    p2    DEMO-103
    Login To Application    ${login_username}    ${invalid_password}
    Verify Login Error Message    ${err_bad_credentials}
    Dismiss Login Error

Test Case 04: Verify required field validation on empty form
    [Tags]    login    regression    p2    DEMO-104
    [Template]    Login Should Fail With
    ${EMPTY}             ${EMPTY}             ${err_username_required}
    ${login_username}    ${EMPTY}             ${err_password_required}

Test Case 05: Verify logout returns user to the login page
    [Tags]    login    regression    smoke    p1    DEMO-105
    Login To Application
    Verify Page Title    Products
    Logout From Application
    Verify User Is On Login Page


*** Keywords ***
Login Should Fail With
    [Arguments]    ${username}    ${password}    ${expected_error}
    Go To Login Page
    Login To Application    ${username}    ${password}
    Verify Login Error Message    ${expected_error}
