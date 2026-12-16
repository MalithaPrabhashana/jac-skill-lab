"""One entry in the journal's list: its day, its mood, its tags and the start of its note, linking to the entry."""

import from "@jac/runtime" { Link }

def EntryCard(item: EntryView, tag: str, onTag: Callable[[str], None]) -> JsxElement;
