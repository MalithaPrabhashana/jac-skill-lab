"""The sidebar: the student's courses, a form to add one, the theme switch and logging out."""

import asyncio;
import from "@jac/runtime" { Link, navigate }

def Sidebar(
    current: str,
    user: str,
    theme: str,
    onTheme: Callable[[], None],
    onSignOut: Callable[[], Coroutine[any, any, None]],
) -> JsxElement;
