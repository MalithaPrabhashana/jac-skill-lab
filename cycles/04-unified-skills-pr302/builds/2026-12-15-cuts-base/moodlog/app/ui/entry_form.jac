"""The form an entry is written and changed in: its date, mood, tags and Markdown note."""

import from "@jac/runtime" { RemoteError, navigate }

def EntryForm(start: EntryView) -> JsxElement;
