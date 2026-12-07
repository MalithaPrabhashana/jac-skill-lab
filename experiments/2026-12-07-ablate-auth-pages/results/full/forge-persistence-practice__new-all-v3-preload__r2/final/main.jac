import from store { Note, add_note, list_notes, update_note, toggle_favorite, delete_note, ListNotes }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
