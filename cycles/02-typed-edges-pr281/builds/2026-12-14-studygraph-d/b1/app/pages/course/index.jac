"""A course's workspace at /course/<id>/<tab>: its header and the Notes, Concept Map, Quiz, Tutor and Progress tabs."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub page(*rest: str) -> JsxPage;
