"""Notes rendered from Markdown with the marked package, and what is shown when marked cannot load."""

import from "@jac/runtime" { unsafe_html }

obj MarkdownKit {
    has ready: bool,
        problem: str,
        render: Ref[any];
}

def use_markdown -> MarkdownKit;

def NoteView(text: str, empty: str = "No note.") -> JsxElement;
