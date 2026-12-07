import from store { Note, add_note, list_notes, get_note, update_note, toggle_favorite, delete_note }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
