"""The sidebar: the student's courses, adding a course, the theme switch and logging out."""

import asyncio;
import from "@jac/runtime" { Link, RemoteError, navigate, sign_out, useLocation }

def:pub Sidebar(who: str, onSignedOut: Callable[[], None]) -> JsxElement;
