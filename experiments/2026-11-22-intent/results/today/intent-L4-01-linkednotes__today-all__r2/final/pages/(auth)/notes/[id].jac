import from "@jac/runtime" { useParams }
import from .note_detail_view { NoteDetailView }

def:pub NoteDetailPage -> JsxPage {
    params = useParams();
    noteId = params["id"];
    if not noteId {
        return <p>Note not found.</p>;
    }
    <NoteDetailView id={noteId} key={noteId} />
}
