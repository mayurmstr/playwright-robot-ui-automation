"""Products (inventory) page locators."""

inventory_list = "//div[@data-test='inventory-list']"
inventory_items = "//div[@data-test='inventory-item']"
inventory_item_names = "//div[@data-test='inventory-item-name']"
inventory_item_prices = "//div[@data-test='inventory-item-price']"
sort_dropdown = "//select[@data-test='product-sort-container']"

# Product details page
details_name = "//div[@data-test='inventory-item-name']"
details_description = "//div[@data-test='inventory-item-desc']"
details_price = "//div[@data-test='inventory-item-price']"
back_to_products_button = "//button[@data-test='back-to-products']"


def get_product_card_xpath(product_name):
    return "//div[@data-test='inventory-item'][.//div[@data-test='inventory-item-name' and normalize-space()='{}']]".format(product_name)


def get_product_link_xpath(product_name):
    return "//div[@data-test='inventory-item-name' and normalize-space()='{}']".format(product_name)


def get_add_to_cart_button_xpath(product_name):
    return get_product_card_xpath(product_name) + "//button[starts-with(@data-test,'add-to-cart')]"


def get_remove_button_xpath(product_name):
    return get_product_card_xpath(product_name) + "//button[starts-with(@data-test,'remove')]"


def get_product_price_xpath(product_name):
    return get_product_card_xpath(product_name) + "//div[@data-test='inventory-item-price']"
