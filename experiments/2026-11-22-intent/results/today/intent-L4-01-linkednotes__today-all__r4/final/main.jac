import from store {
    Note, NoteSummary, LinkedNoteView, NoteDetail, RelatedNoteView,
    list_notes, get_note, create_note, update_note, delete_note,
    link_notes, unlink_notes, related_notes
}
import from ai { summarize_note, ask_about_notes }

import ".styles.global.css";

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
