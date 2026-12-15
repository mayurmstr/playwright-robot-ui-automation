*** Settings ***
Documentation     Cart and checkout keywords: cart contents, the information form,
...               order overview totals and order completion.
Resource     ../../../Helper/loader.robot
Resource     ../../Inventory/Keywords/inventory_keywords.robot
Library      ../Locators/checkout_locators.py
Variables    ../Locators/checkout_locators.py


*** Keywords ***
Add Products To Cart
    [Arguments]    @{product_names}
    Go To Products Page
    FOR    ${product}    IN    @{product_names}
        Add Product To Cart    ${product}
    END
    ${count}=    Get Length    ${product_names}
    Cart Badge Should Show    ${count}

Verify Products In Cart
    [Arguments]    @{product_names}
    ${expected}=    Get Length    ${product_names}
    ${actual}=    Get Element Count    ${cart_items}
    Should Be Equal As Integers    ${actual}    ${expected}
    FOR    ${product}    IN    @{product_names}
        ${item}=    Get Cart Item Xpath    ${product}
        Wait For Elements State    ${item}    visible
    END

Get Cart Items Total
    [Documentation]    Sums the prices of the given products as shown in the cart.
    [Arguments]    @{product_names}
    VAR    ${total}    ${0}
    FOR    ${product}    IN    @{product_names}
        ${locator}=    Get Cart Item Price Xpath    ${product}
        ${price_text}=    Wait And Get Text    ${locator}
        ${price}=    Parse Price    ${price_text}
        ${total}=    Evaluate    round(${total} + ${price}, 2)
    END
    RETURN    ${total}

Start Checkout
    Wait And Click On Element    ${checkout_button}
    Verify Page Title    Checkout: Your Information

Fill Checkout Information
    [Arguments]    ${first_name}    ${last_name}    ${postal_code}
    steplog    Fill checkout information
    Wait And Input Text    ${first_name_input}    ${first_name}
    Wait And Input Text    ${last_name_input}    ${last_name}
    Wait And Input Text    ${postal_code_input}    ${postal_code}
    Wait And Click On Element    ${continue_button}

Verify Checkout Error
    [Arguments]    ${expected_error}
    Element Text Should Be    ${checkout_error_message}    ${expected_error}

Verify Order Summary Totals
    [Documentation]    Checks subtotal == sum of item prices and total == subtotal + tax.
    [Arguments]    ${expected_subtotal}
    Verify Page Title    Checkout: Overview
    ${subtotal_text}=    Wait And Get Text    ${summary_subtotal}
    ${tax_text}=    Wait And Get Text    ${summary_tax}
    ${total_text}=    Wait And Get Text    ${summary_total}
    ${subtotal}=    Parse Price    ${subtotal_text}
    ${tax}=    Parse Price    ${tax_text}
    ${total}=    Parse Price    ${total_text}
    Should Be Equal As Numbers    ${subtotal}    ${expected_subtotal}
    ${expected_total}=    Evaluate    round(${subtotal} + ${tax}, 2)
    Should Be Equal As Numbers    ${total}    ${expected_total}

Finish Checkout
    Wait And Click On Element    ${finish_button}
    Verify Page Title    Checkout: Complete!
