import from store { Note, add_note, list_notes, update_note, delete_note, toggle_favorite, get_note }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
