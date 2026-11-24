import from store {
    create_note, list_notes, get_note, update_note, delete_note,
    link_notes, get_related_notes,
    summarize_note, answer_question
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
