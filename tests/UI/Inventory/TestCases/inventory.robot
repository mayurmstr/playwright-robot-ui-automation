*** Settings ***
Documentation     Product listing, sorting, details and add-to-cart scenarios.
Resource          ../../../Helper/loader.robot
Resource          ../Keywords/inventory_keywords.robot
Library           ../Locators/inventory_locators.py
Variables         ../Locators/inventory_locators.py
Variables         ../Variables/inventory_variables.py

Suite Setup       Open Application And Login
Suite Teardown    Logout And Close Browser
Test Setup        Go To Products Page
Test Teardown     Run Keyword If Test Failed    Take Screenshot


*** Test Cases ***
Test Case 01: Verify all products are listed
    [Tags]    inventory    regression    smoke    p1    DEMO-201
    Wait Until Count Of Element Visible    ${inventory_items}    ${expected_product_count}
    ${count}=    Get Element Count    ${inventory_items}
    Should Be Equal As Integers    ${count}    ${expected_product_count}

Test Case 02: Verify sorting products by name
    [Tags]    inventory    regression    p2    DEMO-202
    Sort Products By    ${sort_name_desc}
    Verify Products Are Sorted By Name    descending=${True}
    Sort Products By    ${sort_name_asc}
    Verify Products Are Sorted By Name    descending=${False}

Test Case 03: Verify sorting products by price
    [Tags]    inventory    regression    p2    DEMO-203
    Sort Products By    ${sort_price_asc}
    Verify Products Are Sorted By Price    descending=${False}
    Sort Products By    ${sort_price_desc}
    Verify Products Are Sorted By Price    descending=${True}

Test Case 04: Verify product details page
    [Tags]    inventory    regression    p2    DEMO-204
    ${price}=    Get Product Price    ${product_backpack}
    Open Product Details    ${product_backpack}
    Verify Product Details    ${product_backpack}    ${price}
    Wait And Click On Element    ${back_to_products_button}
    Verify Page Title    Products

Test Case 05: Verify adding and removing products updates the cart badge
    [Tags]    inventory    regression    smoke    p1    DEMO-205
    Reset Application State
    Cart Badge Should Show    0
    Add Product To Cart    ${product_backpack}
    Add Product To Cart    ${product_bike_light}
    Cart Badge Should Show    2
    Remove Product From Cart On Products Page    ${product_backpack}
    Cart Badge Should Show    1
    [Teardown]    Run Keywords    Run Keyword If Test Failed    Take Screenshot
    ...    AND    Reset Application State
