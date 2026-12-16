"""The main window: the shelves on the left, and the chosen shelf's notes, or what a search found, on the right."""

import from "@jac/runtime" { RemoteError, navigate }
import from js { JsNull }

def focus_field(id: str);

def:pub page -> JsxPage;
