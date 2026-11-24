import from server.notes { Note, RelatedResult, create_note, list_notes, get_note, update_note, delete_note, link_notes, unlink_notes, get_linked_notes, get_related_notes }
import from server.ai { summarize_note, ask_notes }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
