import from store.models { Note }
import from store.notes {
    create_note, get_note, list_notes, update_note, delete_note,
    link_notes, unlink_notes, get_links
}
import from store.graph { get_related_notes }
import from store.ai { summarize_note, answer_about_note, SummaryResult, AnswerResult }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
