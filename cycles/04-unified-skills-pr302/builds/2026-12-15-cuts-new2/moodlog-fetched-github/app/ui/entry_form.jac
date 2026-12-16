"""The form that writes an entry or changes one, keeping an unsaved draft in the browser so a reload loses nothing."""

import from js { JsNull }
import from "@jac/runtime" { Link, RemoteError, navigate, signed_in_as }

def split_tags(text: str) -> list[str];

def draft_key(who: str, start: EntryView | None) -> str;

def EntryForm(start: EntryView | None = None) -> JsxElement;
