"""A date field drawn by flatpickr, marking the days that have an entry; a plain date field if flatpickr cannot load."""

def iso_of(d: any) -> str;

def:pub DatePicker(
    value: str, onPick: any, marked: dict[str, str], name: str = "day", current: str = ""
) -> JsxElement;
