import from store {
    Note, create_note, get_note, list_notes, delete_note,
    link_notes, unlink_notes, get_related_notes
}
import from ai { summarize_note, answer_question }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
