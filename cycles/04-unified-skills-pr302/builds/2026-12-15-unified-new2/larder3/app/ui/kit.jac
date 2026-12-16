"""Small pieces every page uses: money and quantity formats, allergen chips, a spinner and an error box with retry."""

glob ALLERGEN_LIST: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     DAY_NAMES: list[str] = [
         "Monday",
         "Tuesday",
         "Wednesday",
         "Thursday",
         "Friday",
         "Saturday",
         "Sunday",
     ];

def money(v: float) -> str;

def unit_price(v: float, unit: str) -> str;

def qty(v: float) -> str;

def Chips(items: list[str], tone: str = "warn") -> JsxElement;

def Spinner(label: str = "Loading…") -> JsxElement;

def ErrorBox(message: str, retry: any = None, retry_label: str = "Try again") -> JsxElement;

def Empty(title: str, children: any = None) -> JsxElement;
