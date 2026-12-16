"""A date field drawn with flatpickr that marks days already holding an entry; a plain date input if flatpickr fails."""

obj Picker {
    has fp: any,
        marks: dict[str, DayMood];
}

def mark_day(marks: dict[str, DayMood], day_elem: any);

def DateField(
    id: str, value: str, onPick: Callable[[str], None], days: list[DayMood]
) -> JsxElement;
