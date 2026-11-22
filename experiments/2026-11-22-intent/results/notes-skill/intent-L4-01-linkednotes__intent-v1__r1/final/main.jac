import from store { Note, RelatedNotes, create_note, list_notes, get_note, update_note, delete_note, link_notes, unlink_notes, linked_notes, other_notes, related_notes }
import from ai { summarize_note, ask_about_notes }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
