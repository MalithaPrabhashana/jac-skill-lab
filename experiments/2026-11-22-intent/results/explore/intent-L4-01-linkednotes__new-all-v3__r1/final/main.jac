import from store { Note, RelatedNote, list_notes, create_note, update_note, delete_note, link_notes, unlink_notes, direct_links, related_notes }
import from ai { summarize_note, ask_about_notes }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
