*** Settings ***
Documentation     Keywords for the JSONPlaceholder posts API: one keyword per HTTP call,
...               plus schema and response-time checks. Every request keyword asserts the
...               expected status code and returns the full response object.
Library           Collections
Library           RequestsLibrary
Library           ../Lib/api_lib.py
Variables         ../Variables/api_variables.py


*** Keywords ***
Create API Session
    [Documentation]    Opens the `api` session against ${api_base_url}.
    ...    Gateway errors (502/503/504) are retried with backoff for every method,
    ...    because the sample API is a shared public service. Other statuses,
    ...    including 4xx, are never retried, so real failures still surface.
    VAR    @{retry_statuses}    ${502}    ${503}    ${504}
    VAR    @{retry_methods}    GET    POST    PUT    PATCH    DELETE
    Create Session    api    ${api_base_url}    verify=True    disable_warnings=1    timeout=15
    ...    max_retries=3    backoff_factor=1
    ...    retry_status_list=${retry_statuses}    retry_method_list=${retry_methods}

# ---------------------------------------------------------------------------
# Requests
# ---------------------------------------------------------------------------

Get All Posts
    [Documentation]    GET /posts, optionally filtered by query parameters (e.g. userId=1).
    [Arguments]    &{params}
    ${response}=    GET On Session    api    ${posts_endpoint}    params=${params}    expected_status=200
    RETURN    ${response}

Get Post By Id
    [Documentation]    GET /posts/<id> and assert the status code.
    [Arguments]    ${post_id}    ${expected_status}=200
    ${response}=    GET On Session    api    ${posts_endpoint}/${post_id}    expected_status=${expected_status}
    RETURN    ${response}

Create Post
    [Documentation]    POST /posts with a new post.
    [Arguments]    ${title}    ${body}    ${user_id}=1
    VAR    &{payload}    title=${title}    body=${body}    userId=${{int($user_id)}}
    ${response}=    POST On Session    api    ${posts_endpoint}    json=${payload}    expected_status=201
    RETURN    ${response}

Replace Post
    [Documentation]    PUT /posts/<id> with a full replacement body.
    [Arguments]    ${post_id}    ${title}    ${body}    ${user_id}=1
    VAR    &{payload}    id=${{int($post_id)}}    title=${title}    body=${body}    userId=${{int($user_id)}}
    ${response}=    PUT On Session    api    ${posts_endpoint}/${post_id}    json=${payload}    expected_status=200
    RETURN    ${response}

Patch Post
    [Documentation]    PATCH /posts/<id> with only the given fields.
    [Arguments]    ${post_id}    &{fields}
    ${response}=    PATCH On Session    api    ${posts_endpoint}/${post_id}    json=${fields}    expected_status=200
    RETURN    ${response}

Delete Post
    [Documentation]    DELETE /posts/<id>.
    [Arguments]    ${post_id}
    ${response}=    DELETE On Session    api    ${posts_endpoint}/${post_id}    expected_status=200
    RETURN    ${response}

# ---------------------------------------------------------------------------
# Assertions
# ---------------------------------------------------------------------------

Response Should Match Schema
    [Documentation]    Validates the JSON body of ${response} against a JSON schema (dict).
    [Arguments]    ${response}    ${schema}
    Validate Json Schema    ${response.json()}    ${schema}

Response Time Should Be Below
    [Documentation]    Fails when the request took longer than ${max_seconds}.
    [Arguments]    ${response}    ${max_seconds}=${max_response_time}
    ${elapsed}=    Get Response Time In Seconds    ${response}
    info    ${response.request.method} ${response.request.path_url} took ${elapsed}s
    Should Be True    ${elapsed} < ${max_seconds}
    ...    msg=Response took ${elapsed}s, expected below ${max_seconds}s

Post Should Have Values
    [Documentation]    Asserts each given field of the post in ${response} equals the expected value.
    [Arguments]    ${response}    &{expected}
    VAR    ${post}    ${response.json()}
    FOR    ${field}    ${value}    IN    &{expected}
        Should Be Equal As Strings    ${post}[${field}]    ${value}    msg=Field '${field}' differs
    END

Verify User Has Posts
    [Documentation]    Data-driven check: GET /posts?userId=<id> returns the expected number
    ...                of posts, all owned by that user.
    [Arguments]    ${user_id}    ${expected_count}
    ${response}=    Get All Posts    userId=${user_id}
    VAR    ${posts}    ${response.json()}
    IF    ${expected_count} > 0
        Response Should Match Schema    ${response}    ${post_list_schema}
    END
    Length Should Be    ${posts}    ${expected_count}
    FOR    ${post}    IN    @{posts}
        Should Be Equal As Integers    ${post}[userId]    ${user_id}
    END
