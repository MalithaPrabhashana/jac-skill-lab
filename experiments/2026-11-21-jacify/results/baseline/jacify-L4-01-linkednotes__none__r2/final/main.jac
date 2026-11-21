"""Linked notes - entry point. File-based routing lives in pages/."""

import from store { add_note, list_notes, get_note, delete_note, link, unlink, related }
import from ai { note_insight, ask, find_notes }

def:pub app(children: JsxElement) -> JsxElement {
    <>{children}</>
}
