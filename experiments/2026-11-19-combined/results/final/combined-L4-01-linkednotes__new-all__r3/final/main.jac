"""Linked Notes server API."""

import from store { Note, LinksTo, NoteSummary, NoteView, add_note, list_notes, get_note,
                    delete_note, link, unlink, related }
import from ai { Insight, note_insight, ask, find_notes }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
