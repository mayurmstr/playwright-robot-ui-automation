*** Settings ***
Documentation     Logging keywords (info, debug, steplog) and the failure screenshot.


*** Keywords ***
info
    [Arguments]    ${message}
    Log    Info --> ${message}
    Log To Console    ${\n}Info --> ${message}

debug
    [Arguments]    ${message}
    Log    Debug --> ${message}    DEBUG

steplog
    [Arguments]    ${message}
    Log    ===== ${message} =====
    Log To Console    ${\n}==================== ${message} ====================

Take Screenshot
    [Documentation]    Saves a full-page screenshot named after the current suite.
    ${safe_suite}=    Evaluate    re.sub(r'[^A-Za-z0-9_-]', '_', $SUITE_NAME or 'unknown')[:200]    re
    Browser.Take Screenshot    filename=${OUTPUT_DIR}${/}browser-screenshot-${safe_suite}-{index}    fullPage=True
