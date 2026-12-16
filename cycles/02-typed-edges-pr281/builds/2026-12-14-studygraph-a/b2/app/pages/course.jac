"""A course's screen: the tab the address names, inside the sidebar and course header."""

import from "@jac/runtime" { navigate, signed_in }

def:pub page(id: str, tab: str) -> JsxPage;
