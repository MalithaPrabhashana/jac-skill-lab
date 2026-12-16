"""A note's Markdown shown as HTML by the marked package, or as plain text with a message when marked cannot load."""

import from "@jac/runtime" { unsafe_html }

glob renderer: any = None;

def escape_html(text: str) -> str;

def safe_url(href: any) -> bool;

def keep_links_safe(token: any);

def raw_html_as_text(token: any) -> str;

async def markdown_renderer -> any;

def:pub Markdown(text: str) -> JsxElement;
