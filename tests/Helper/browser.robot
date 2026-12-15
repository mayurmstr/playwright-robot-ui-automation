*** Settings ***
Documentation     Browser bootstrap keywords. The browser is chosen by the ${browser}
...               variable (Chrome, headlessChrome, Firefox, headlessFirefox).


*** Keywords ***
Set System Type
    ${os}=    Evaluate    platform.system()    platform
    VAR    ${SYSTEM}    ${os}    scope=GLOBAL    # robocop: off=no-global-variable
    debug    Operating system: ${SYSTEM}

Open Configured Browser
    [Documentation]    Opens the browser configured by ${browser} with a fresh context and page.
    Set System Type
    VAR    ${DOWNLOAD_DIR}    ${EXECDIR}${/}Results${/}downloads    scope=GLOBAL    # robocop: off=no-global-variable
    Create Directory    ${DOWNLOAD_DIR}
    IF    '${browser}' == 'Chrome'
        New Browser    chromium    headless=False    downloadsPath=${DOWNLOAD_DIR}    slowMo=${slow_mo}    timeout=90s
    ELSE IF    '${browser}' == 'headlessChrome'
        New Browser    chromium    headless=True    downloadsPath=${DOWNLOAD_DIR}    timeout=90s
    ELSE IF    '${browser}' == 'Firefox'
        New Browser    firefox    headless=False    downloadsPath=${DOWNLOAD_DIR}    slowMo=${slow_mo}    timeout=90s
    ELSE IF    '${browser}' == 'headlessFirefox'
        New Browser    firefox    headless=True    downloadsPath=${DOWNLOAD_DIR}    timeout=90s
    ELSE
        Fail    Unsupported browser '${browser}'. Use Chrome, headlessChrome, Firefox or headlessFirefox.
    END
    New Context    viewport={'width': 1920, 'height': 1080}    acceptDownloads=True
    Set Browser Timeout    ${configurable_wait_time}
    New Page
    info    Opened ${browser}

Open Application
    [Documentation]    Opens the configured browser and navigates to ${base_url}.
    [Arguments]    ${path}=${EMPTY}
    Open Configured Browser
    Go To    ${base_url}${path}

Close Application
    Close Browser    ALL
