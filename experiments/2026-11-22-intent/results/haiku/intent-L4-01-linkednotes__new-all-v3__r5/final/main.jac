import from store.notes {
    create_note, list_notes, get_note, update_note, delete_note,
    link_notes, get_related_notes
}
import from store.ai { summarize_note, answer_about_notes }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
