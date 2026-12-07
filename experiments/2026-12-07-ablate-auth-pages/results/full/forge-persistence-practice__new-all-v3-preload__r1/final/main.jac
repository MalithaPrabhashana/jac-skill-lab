import from store { Note, add_note, get_note, edit_note, toggle_favorite, delete_note, ListNotes }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
