"""Locators shared across modules (header, side menu, login form).

Static locators are module-level strings (import with `Variables`);
dynamic locators are functions returning XPath (import with `Library`).
"""

# Login form
login_username_input = "//input[@data-test='username']"
login_password_input = "//input[@data-test='password']"
login_button = "//input[@data-test='login-button']"
login_error_message = "//h3[@data-test='error']"

# Header
app_logo = "//div[@class='app_logo']"
page_title = "//span[@data-test='title']"
shopping_cart_link = "//a[@data-test='shopping-cart-link']"
shopping_cart_badge = "//span[@data-test='shopping-cart-badge']"

# Side (burger) menu
burger_menu_button = "//button[@id='react-burger-menu-btn']"
menu_close_button = "//button[@id='react-burger-cross-btn']"
logout_link = "//a[@data-test='logout-sidebar-link']"
reset_app_state_link = "//a[@data-test='reset-sidebar-link']"


def get_menu_item_xpath(item_text):
    """Side-menu entry by its visible text, e.g. 'All Items', 'About'."""
    return "//nav[contains(@class,'bm-item-list')]//a[normalize-space()='{}']".format(item_text)
