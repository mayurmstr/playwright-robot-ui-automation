*** Settings ***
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
