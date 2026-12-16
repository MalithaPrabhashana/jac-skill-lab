"""One course: its header and the Notes, Concept Map, Quiz, Tutor and Progress tabs."""

import from "@jac/runtime" { RemoteError, navigate }
import from js { JsNull }

glob TABS: list[str] = ["notes", "map", "quiz", "tutor", "progress"];

def tab_title(t: str) -> str;
def initial_tab -> str;
def:pub page(id: str) -> JsxPage;
