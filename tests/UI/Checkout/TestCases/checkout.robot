*** Settings ***
Documentation     End-to-end cart and checkout scenarios.
Resource          ../../../Helper/loader.robot
Resource          ../Keywords/checkout_keywords.robot
Library           ../Locators/checkout_locators.py
Variables         ../Locators/checkout_locators.py
Variables         ../Variables/checkout_variables.py

Suite Setup       Open Application And Login
Suite Teardown    Logout And Close Browser
Test Teardown     Run Keyword If Test Failed    Take Screenshot


*** Test Cases ***
Test Case 01: Verify products added to cart appear in the cart
    [Tags]    checkout    regression    smoke    p1    DEMO-301
    Add Products To Cart    @{checkout_products}
    Go To Cart
    Verify Products In Cart    @{checkout_products}

Test Case 02: Verify required fields on the checkout information form
    [Tags]    checkout    regression    p2    DEMO-302
    Depends On Test    Test Case 01: Verify products added to cart appear in the cart
    Go To Cart
    Start Checkout
    Fill Checkout Information    ${EMPTY}    ${EMPTY}    ${EMPTY}
    Verify Checkout Error    ${err_first_name_required}
    Fill Checkout Information    ${customer}[first_name]    ${EMPTY}    ${EMPTY}
    Verify Checkout Error    ${err_last_name_required}
    Fill Checkout Information    ${customer}[first_name]    ${customer}[last_name]    ${EMPTY}
    Verify Checkout Error    ${err_postal_code_required}

Test Case 03: Verify complete checkout with correct order totals
    [Tags]    checkout    regression    smoke    p1    DEMO-303
    Depends On Test    Test Case 01: Verify products added to cart appear in the cart
    Go To Cart
    ${expected_subtotal}=    Get Cart Items Total    @{checkout_products}
    Start Checkout
    Fill Checkout Information    ${customer}[first_name]    ${customer}[last_name]    ${customer}[postal_code]
    Verify Order Summary Totals    ${expected_subtotal}
    Finish Checkout
    Element Text Should Be    ${complete_header}    ${order_complete_message}
    Cart Badge Should Show    0
    Wait And Click On Element    ${back_home_button}
    Verify Page Title    Products
