"""A course's page: its name, its tabs (Notes, Concept Map, Quiz, Tutor, Progress) and the open tab."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub page(id: str, tab: str) -> JsxPage;
