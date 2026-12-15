"""Cart and checkout page locators."""

# Cart
cart_items = "//div[@data-test='inventory-item']"
checkout_button = "//button[@data-test='checkout']"
continue_shopping_button = "//button[@data-test='continue-shopping']"

# Checkout step one: your information
first_name_input = "//input[@data-test='firstName']"
last_name_input = "//input[@data-test='lastName']"
postal_code_input = "//input[@data-test='postalCode']"
continue_button = "//input[@data-test='continue']"
checkout_error_message = "//h3[@data-test='error']"

# Checkout step two: overview
summary_subtotal = "//div[@data-test='subtotal-label']"
summary_tax = "//div[@data-test='tax-label']"
summary_total = "//div[@data-test='total-label']"
finish_button = "//button[@data-test='finish']"

# Checkout complete
complete_header = "//h2[@data-test='complete-header']"
back_home_button = "//button[@data-test='back-to-products']"


def get_cart_item_xpath(product_name):
    return "//div[@data-test='inventory-item'][.//div[@data-test='inventory-item-name' and normalize-space()='{}']]".format(product_name)


def get_cart_item_price_xpath(product_name):
    return get_cart_item_xpath(product_name) + "//div[@data-test='inventory-item-price']"
