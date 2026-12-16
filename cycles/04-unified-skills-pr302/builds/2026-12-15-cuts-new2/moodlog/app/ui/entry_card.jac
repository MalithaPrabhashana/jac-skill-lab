"""One entry shown whole: its date, its mood, its tags as filters, its note, and the links to change it."""

import from "@jac/runtime" { Link }

def:pub EntryCard(item: EntryView, onTag: any, onDelete: any) -> JsxElement;
