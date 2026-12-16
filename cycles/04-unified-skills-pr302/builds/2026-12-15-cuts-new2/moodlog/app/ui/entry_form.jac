"""The form that writes an entry: its date, its mood from 1 to 5, its tags and its note."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub EntryForm(start: EntryView) -> JsxElement;
