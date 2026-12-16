"""The pieces every page shares: a spinner, an error with a retry button, and the light and dark theme switch."""

import from js { JsNull }

def Spinner(label: str = "Loading…") -> JsxElement;

def ErrorBox(message: str, onRetry: any = None) -> JsxElement | None;

def Notice(message: str, tone: str = "ok") -> JsxElement | None;

def saved_theme -> str;

def apply_theme(theme: str);

def ThemeSwitch -> JsxElement;

def money(amount: float) -> str;

def qty_text(amount: float) -> str;

def unit_price(amount: float) -> str;
