"""One entry, by the id in its address: its day, mood, tags and note, with edit and delete."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub page(id: str) -> JsxPage;
