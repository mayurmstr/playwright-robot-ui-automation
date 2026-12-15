*** Settings ***
Documentation     Sample REST API tests against https://jsonplaceholder.typicode.com
Resource          ../../Helper/loader.robot
Resource          ../Keywords/api_keywords.robot

Suite Setup       Create API Session
Suite Teardown    Delete All Sessions


*** Test Cases ***
Test Case 01: Verify fetching a post by id
    [Tags]    api    regression    smoke    DEMO-401
    ${post}=    Get Post By Id    1
    Should Be Equal As Integers    ${post}[id]    1
    Dictionary Should Contain Key    ${post}    title
    Should Not Be Empty    ${post}[body]

Test Case 02: Verify creating a post
    [Tags]    api    regression    DEMO-402
    ${title}=    Create Random String    10    prefix=Auto_
    ${post}=    Create Post    ${title}    Created by Robot Framework
    Should Be Equal As Strings    ${post}[title]    ${title}
    Dictionary Should Contain Key    ${post}    id
