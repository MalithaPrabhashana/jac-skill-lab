"""A course's page: its name, the tabs Notes, Concept Map, Quiz, Tutor and Progress, and the open tab."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def tab_list -> list[list[str]];

def TabBody(id: str, tab: str) -> JsxElement;

def:pub page(id: str, tab: str) -> JsxPage;
