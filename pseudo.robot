*** Settings ***
Library           Browser
Library           RequestsLibrary
Library           Collections
Library           OperatingSystem
Library           Process
Library           pseudo.py     # Esimerkkikirjasto rinnakkais-POSTeille
Suite Setup       Open Browser And Login
Suite Teardown    Close Browser

*** Variables ***
# OIKEAT arvot korvataan omassa ympäristössä, ei julkaista GitHubissa
${LOGIN_URL}      https://example.com/login
${POST_URL}       https://example.com/api/submit
${USERNAME}       demo_user
${PASSWORD}       demo_pass
${COUNT}          10
${MAX_WORKERS}    5


*** Keywords ***
Open Browser And Login
    New Browser    chromium    headless=True
    New Page       ${LOGIN_URL}

    # Generic login fields
    Fill Text      input[name="username"]    ${USERNAME}
    Fill Text      input[name="password"]    ${PASSWORD}
    Click          button[name="login"]
    Wait For Elements State    input[name="username"]    hidden    timeout=10s


Get Session Cookie
    # Etsitään geneerinen istuntocookie
    ${cookies_list}=    Get Cookies
    ${cookie_value}=    Set Variable    NONE

    FOR    ${c}    IN    @{cookies_list}
        ${name}=    Get From Dictionary    ${c}    name
        IF    '${name}' == 'SESSIONID'
            ${cookie_value}=    Get From Dictionary    ${c}    value
            Exit For Loop
        END
    END

    Run Keyword If    '${cookie_value}' == 'NONE'    Fail    SESSIONID cookie not found
    Log To Console    Found session cookie: ${cookie_value}

    Set Suite Variable    ${COOKIE_VALUE}    ${cookie_value}


*** Test Cases ***
Login Then Send Parallel Posts
    Get Session Cookie

    # HTTP headers
    &{headers}=    Create Dictionary
    ...    Content-Type=application/x-www-form-urlencoded
    ...    Cookie=SESSIONID=${COOKIE_VALUE}

    # Example payload
    &{data}=    Create Dictionary
    ...    type=DEMO_TYPE
    ...    comment=Example submission

    # Execute N parallel POSTs using custom Python library
    ${results}=    Send Parallel Posts
    ...    ${POST_URL}
    ...    ${headers}
    ...    ${data}
    ...    ${COUNT}
    ...    ${MAX_WORKERS}

    Log To Console    === Parallel POST results ===
    FOR    ${r}    IN    @{results}
        Log To Console     Index=${r['index']}  Status=${r['status_code']}  Time=${r['elapsed']}
    END