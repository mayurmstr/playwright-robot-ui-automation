*** Settings ***
Library      RequestsLibrary
Library      Collections


*** Keywords ***
Create API Session
    Create Session    api    ${api_base_url}    verify=True    disable_warnings=1

Get Post By Id
    [Arguments]    ${post_id}
    ${response}=    GET On Session    api    /posts/${post_id}    expected_status=200
    RETURN    ${response.json()}

Create Post
    [Arguments]    ${title}    ${body}    ${user_id}=1
    ${payload}=    Create Dictionary    title=${title}    body=${body}    userId=${user_id}
    ${response}=    POST On Session    api    /posts    json=${payload}    expected_status=201
    RETURN    ${response.json()}
