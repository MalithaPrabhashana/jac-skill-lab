"""The pieces every page draws with: loading and error states, allergen chips, and the light or dark theme."""

import from js { JsNull }

def Loading(text: str = "Loading…") -> JsxElement;

def Notice(kind: str, text: str, retry: any = None, label: str = "Try again") -> JsxElement | None;

def AllergenChips(allergens: list[str], none_text: str = "none") -> JsxElement;

def saved_theme -> str;

def show_theme(theme: str, keep: bool);

def error_text(err: any, doing: str) -> str;
