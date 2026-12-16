"""A date field drawn with flatpickr, its days with an entry marked; the browser's own if flatpickr cannot load."""

import asyncio;

def DateField(
    value: str,
    marked: list[str],
    onPick: Callable[[str], None],
    name: str = "date",
    label: str = "Date",
) -> JsxElement;
