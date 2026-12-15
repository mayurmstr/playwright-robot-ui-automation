*** Settings ***
Documentation     Product listing keywords: navigation, sorting, product details and
...               add/remove-to-cart actions.
Resource     ../../../Helper/loader.robot
Library      ../Locators/inventory_locators.py
Variables    ../Locators/inventory_locators.py


*** Keywords ***
Go To Products Page
    Go To    ${base_url}/inventory.html
    Verify Page Title    Products

Get All Product Names
    Wait For Elements State    ${inventory_list}    visible
    ${elements}=    Get Elements    ${inventory_item_names}
    VAR    @{names}    @{EMPTY}
    FOR    ${element}    IN    @{elements}
        ${name}=    Get Text    ${element}
        Append To List    ${names}    ${name}
    END
    RETURN    ${names}

Get All Product Prices
    Wait For Elements State    ${inventory_list}    visible
    ${elements}=    Get Elements    ${inventory_item_prices}
    VAR    @{prices}    @{EMPTY}
    FOR    ${element}    IN    @{elements}
        ${price}=    Get Text    ${element}
        Append To List    ${prices}    ${price}
    END
    RETURN    ${prices}

Sort Products By
    [Arguments]    ${sort_value}
    steplog    Sort products by '${sort_value}'
    Wait And Select Option By Value    ${sort_dropdown}    ${sort_value}

Verify Products Are Sorted By Name
    [Arguments]    ${descending}=${False}
    ${names}=    Get All Product Names
    ${sorted}=    Is Sorted    ${names}    descending=${descending}
    Should Be True    ${sorted}    Product names are not sorted (descending=${descending}): ${names}

Verify Products Are Sorted By Price
    [Arguments]    ${descending}=${False}
    ${prices}=    Get All Product Prices
    ${sorted}=    Is Sorted    ${prices}    descending=${descending}    numeric=${True}
    Should Be True    ${sorted}    Product prices are not sorted (descending=${descending}): ${prices}

Add Product To Cart
    [Arguments]    ${product_name}
    steplog    Add '${product_name}' to cart
    ${add_button}=    Get Add To Cart Button Xpath    ${product_name}
    Wait And Click On Element    ${add_button}
    ${remove_button}=    Get Remove Button Xpath    ${product_name}
    Wait For Elements State    ${remove_button}    visible

Remove Product From Cart On Products Page
    [Arguments]    ${product_name}
    steplog    Remove '${product_name}' from cart
    ${remove_button}=    Get Remove Button Xpath    ${product_name}
    Wait And Click On Element    ${remove_button}
    ${add_button}=    Get Add To Cart Button Xpath    ${product_name}
    Wait For Elements State    ${add_button}    visible

Get Product Price
    [Arguments]    ${product_name}
    ${locator}=    Get Product Price Xpath    ${product_name}
    ${price}=    Wait And Get Text    ${locator}
    RETURN    ${price}

Open Product Details
    [Arguments]    ${product_name}
    ${link}=    Get Product Link Xpath    ${product_name}
    Wait And Click On Element    ${link}
    Wait For Elements State    ${back_to_products_button}    visible

Verify Product Details
    [Arguments]    ${product_name}    ${expected_price}
    Element Text Should Be    ${details_name}    ${product_name}
    Element Text Should Be    ${details_price}    ${expected_price}
    ${description}=    Wait And Get Text    ${details_description}
    Should Not Be Empty    ${description}
