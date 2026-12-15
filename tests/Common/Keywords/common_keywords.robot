*** Settings ***
Documentation     Shared keywords used by every module: wait-first interaction
...               wrappers, login/logout and header helpers.
Library           ../Locators/common_locators.py
Variables         ../Locators/common_locators.py


*** Keywords ***
# ---------------------------------------------------------------------------
# Wait-first interaction wrappers — use these instead of raw Click / Fill Text
# ---------------------------------------------------------------------------

Wait And Click On Element
    [Arguments]    ${locator}    ${wait_time}=${configurable_wait_time}
    Wait For Elements State    ${locator}    visible    timeout=${wait_time}
    Wait For Elements State    ${locator}    enabled    timeout=${wait_time}
    TRY
        Click    ${locator}
    EXCEPT
        info    Normal click failed on ${locator}; retrying with a JavaScript click
        Click Element By JavaScript    ${locator}
    END

Wait And Input Text
    [Arguments]    ${locator}    ${text}    ${wait_time}=${configurable_wait_time}
    Wait For Elements State    ${locator}    visible    timeout=${wait_time}
    Wait For Elements State    ${locator}    editable    timeout=${wait_time}
    Fill Text    ${locator}    ${text}

Wait And Input Secret
    [Documentation]    Like Wait And Input Text, but the value is hidden in the log.
    [Arguments]    ${locator}    ${secret}    ${wait_time}=${configurable_wait_time}
    Wait For Elements State    ${locator}    visible    timeout=${wait_time}
    Fill Secret    ${locator}    $secret

Wait And Clear Then Input Text
    [Arguments]    ${locator}    ${text}    ${wait_time}=${configurable_wait_time}
    Wait For Elements State    ${locator}    visible    timeout=${wait_time}
    Clear Text    ${locator}
    Fill Text    ${locator}    ${text}

Wait And Get Text
    [Arguments]    ${locator}    ${wait_time}=${configurable_wait_time}
    Wait For Elements State    ${locator}    visible    timeout=${wait_time}
    ${text}=    Get Text    ${locator}
    RETURN    ${text.strip()}

Wait And Select Option By Value
    [Arguments]    ${locator}    ${value}    ${wait_time}=${configurable_wait_time}
    Wait For Elements State    ${locator}    visible    timeout=${wait_time}
    Select Options By    ${locator}    value    ${value}

Wait And Scroll Element To View
    [Arguments]    ${locator}    ${wait_time}=${configurable_wait_time}
    Wait For Elements State    ${locator}    attached    timeout=${wait_time}
    Scroll To Element    ${locator}

Click Element By JavaScript
    [Documentation]    Fallback click for elements covered by overlays.
    [Arguments]    ${locator}
    ${element}=    Get Element    ${locator}
    Evaluate JavaScript    ${element}    (el) => el.click()

Element Text Should Be
    [Arguments]    ${locator}    ${expected}    ${wait_time}=${configurable_wait_time}
    Wait For Elements State    ${locator}    visible    timeout=${wait_time}
    Get Text    ${locator}    ==    ${expected}

# ---------------------------------------------------------------------------
# Application-level helpers
# ---------------------------------------------------------------------------

Login To Application
    [Documentation]    Submits the login form with the given (or configured) credentials.
    [Arguments]    ${username}=${login_username}    ${password}=${login_password}
    steplog    Login as ${username}
    Wait And Input Text    ${login_username_input}    ${username}
    Wait And Input Secret    ${login_password_input}    ${password}
    Wait And Click On Element    ${login_button}

Open Application And Login
    [Documentation]    Suite Setup helper: opens the browser and logs in as the default user.
    Open Application
    Login To Application
    Verify Page Title    Products

Logout From Application
    steplog    Logout
    Open Side Menu
    Wait And Click On Element    ${logout_link}
    Wait For Elements State    ${login_button}    visible

Logout And Close Browser
    Run Keyword And Ignore Error    Logout From Application
    Close Application

Open Side Menu
    Wait And Click On Element    ${burger_menu_button}
    Wait For Elements State    ${logout_link}    visible

Reset Application State
    [Documentation]    Clears the cart via the side menu so each test starts clean.
    Open Side Menu
    Wait And Click On Element    ${reset_app_state_link}
    Wait And Click On Element    ${menu_close_button}
    Wait For Elements State    ${shopping_cart_badge}    detached

Verify Page Title
    [Arguments]    ${expected_title}
    Element Text Should Be    ${page_title}    ${expected_title}

Get Cart Badge Count
    [Documentation]    Returns the number on the cart badge, or 0 when no badge is shown.
    ${count}=    Get Element Count    ${shopping_cart_badge}
    IF    ${count} == 0    RETURN    ${0}
    ${text}=    Get Text    ${shopping_cart_badge}
    RETURN    ${text}

Cart Badge Should Show
    [Arguments]    ${expected_count}
    ${actual}=    Get Cart Badge Count
    Should Be Equal As Integers    ${actual}    ${expected_count}

Go To Cart
    Wait And Click On Element    ${shopping_cart_link}
    Verify Page Title    Your Cart
