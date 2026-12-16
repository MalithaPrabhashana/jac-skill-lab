"""A note's own window: its title and text, saved as they are typed, the shelf it is on, and deleting it."""

import asyncio;
import from "@jac/runtime" { RemoteError }

glob SAVE_AFTER_MS: int = 400;

def:pub page(id: str) -> JsxPage;
