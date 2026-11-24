import from notes {
    NoteView, RelatedNoteView,
    create_note, list_notes, get_note, update_note, delete_note,
    link_notes, unlink_notes, related_notes
}
import from ai { summarize_note, ask_about_notes }

import ".styles.global.css";

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
