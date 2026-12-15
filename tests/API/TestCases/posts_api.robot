*** Settings ***
Documentation     CRUD, negative, schema and response-time tests for the posts resource of
...               https://jsonplaceholder.typicode.com. JSONPlaceholder fakes writes: POST, PUT,
...               PATCH and DELETE return realistic responses but nothing is persisted.
Resource          ../../Helper/loader.robot
Resource          ../Keywords/api_keywords.robot
Variables         ../Variables/api_variables.py

Suite Setup       Create API Session
Suite Teardown    Delete All Sessions


*** Test Cases ***
Test Case 01: Verify fetching a post by id
    [Tags]    api    regression    smoke    DEMO-401
    ${response}=    Get Post By Id    1
    Response Should Match Schema    ${response}    ${post_schema}
    Post Should Have Values    ${response}    id=1    userId=1

Test Case 02: Verify creating a post
    [Tags]    api    regression    DEMO-402
    ${title}=    Create Random String    10    prefix=Auto_
    ${response}=    Create Post    ${title}    Created by Robot Framework    user_id=7
    Response Should Match Schema    ${response}    ${post_schema}
    Post Should Have Values    ${response}    title=${title}    userId=7    id=101

Test Case 03: Verify listing all posts returns the full collection
    [Tags]    api    regression    smoke    DEMO-403
    ${response}=    Get All Posts
    Response Should Match Schema    ${response}    ${post_list_schema}
    Length Should Be    ${response.json()}    ${expected_post_count}
    Should Start With    ${response.headers}[Content-Type]    application/json

Test Case 04: Verify replacing a post with PUT
    [Tags]    api    regression    DEMO-404
    ${response}=    Replace Post    1    ${updated_title}    ${updated_body}
    Response Should Match Schema    ${response}    ${post_schema}
    Post Should Have Values    ${response}    id=1    title=${updated_title}    body=${updated_body}

Test Case 05: Verify updating a single field with PATCH
    [Tags]    api    regression    DEMO-405
    ${original}=    Get Post By Id    1
    ${response}=    Patch Post    1    title=${patched_title}
    Post Should Have Values    ${response}    title=${patched_title}    body=${original.json()}[body]

Test Case 06: Verify deleting a post
    [Tags]    api    regression    DEMO-406
    ${response}=    Delete Post    1
    Should Be Empty    ${response.json()}

Test Case 07: Verify fetching a missing post returns 404
    [Tags]    api    regression    negative    DEMO-407
    ${response}=    Get Post By Id    ${missing_post_id}    expected_status=404
    Should Be Empty    ${response.json()}

Test Case 08: Verify post endpoints respond within the time limit
    [Tags]    api    regression    performance    DEMO-408
    ${list}=    Get All Posts
    Response Time Should Be Below    ${list}
    ${single}=    Get Post By Id    1
    Response Time Should Be Below    ${single}

Test Case 09: Verify each user owns the expected number of posts
    [Tags]    api    regression    data_driven    DEMO-409
    [Template]    Verify User Has Posts
    # user_id    expected_count
    1    ${posts_per_user}
    5    ${posts_per_user}
    10    ${posts_per_user}
    11    0
