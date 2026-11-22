import from store {
    Note,
    RelatedNote,
    create_note,
    list_notes,
    get_note,
    update_note,
    delete_note,
    link_notes,
    unlink_notes,
    get_related_notes,
    summarize_note,
    ask_about_notes
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
