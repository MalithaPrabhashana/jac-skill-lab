"""Tags: the field they are typed into, and the chips that show them."""

def split_tags(text: str) -> list[str];

def TagChips(tags: list[str], onPick: Callable[[str], None] | None = None) -> JsxElement | None;
