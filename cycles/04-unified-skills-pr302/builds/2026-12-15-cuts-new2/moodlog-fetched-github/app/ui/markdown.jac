"""A note shown as Markdown, rendered with the marked package, or as plain text with a message when marked fails to load."""

import from "@jac/runtime" { unsafe_html }

def render_markdown(render: any, text: str) -> str | None;

def Markdown(text: str, className: str = "", quiet: bool = False) -> JsxElement;
