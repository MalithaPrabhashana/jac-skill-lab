import from store {
    Note,
    add_note,
    list_notes,
    get_note,
    update_note,
    delete_note,
    toggle_favorite
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
