*** Settings ***
Documentation     Login page keywords: navigation, error-message checks and the
...               template keyword used by the data-driven login matrix.
Resource     ../../../Helper/loader.robot
Variables    ../Locators/login_locators.py


*** Keywords ***
Go To Login Page
    Go To    ${base_url}
    Wait For Elements State    ${login_logo}    visible

Verify Login Error Message
    [Arguments]    ${expected_message}
    steplog    Verify login error: ${expected_message}
    Element Text Should Be    ${login_error_message}    ${expected_message}
    Wait For Elements State    ${username_error_icon}    visible

Dismiss Login Error
    Wait And Click On Element    ${error_close_button}
    Wait For Elements State    ${login_error_message}    detached

Verify User Is On Login Page
    Wait For Elements State    ${login_button}    visible
    ${url}=    Get Url
    Should Be Equal As Strings    ${url.rstrip('/')}    ${base_url.rstrip('/')}

Login Should Result In
    [Documentation]    Template for the data-driven login matrix. ${expected_outcome} is
    ...                `success` (lands on the page titled ${expected_message}, then logs out)
    ...                or `error` (the login form shows ${expected_message}).
    [Arguments]    ${username}    ${password}    ${expected_outcome}    ${expected_message}
    Login To Application    ${username}    ${password}
    IF    '${expected_outcome}' == 'success'
        Verify Page Title    ${expected_message}
        Logout From Application
    ELSE IF    '${expected_outcome}' == 'error'
        Verify Login Error Message    ${expected_message}
    ELSE
        Fail    Unknown expected_outcome '${expected_outcome}'; use 'success' or 'error'.
    END
