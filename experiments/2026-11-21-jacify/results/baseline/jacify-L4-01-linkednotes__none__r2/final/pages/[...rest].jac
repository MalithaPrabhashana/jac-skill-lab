"""Anything else goes to the notes list (which bounces to login if needed)."""

import from "@jac/runtime" { Navigate }

def:pub CatchAllPage -> JsxPage {
    <Navigate to="/notes" replace={True}/>
}
