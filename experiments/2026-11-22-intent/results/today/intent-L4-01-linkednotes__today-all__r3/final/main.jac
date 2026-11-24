"""LinkedNotes - entry point.

Server endpoints live in notes_data.jac (CRUD + linking + related-note graph
traversal) and ai.jac (summarize + ask). Pages live under pages/ (file-based
routing) and import those endpoints directly.
"""

import from notes_data { list_notes, get_note, create_note, update_note, delete_note, link_notes, unlink_notes, related_notes }
import from ai { summarize_note, ask_notes }

import ".styles.global.css";

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
