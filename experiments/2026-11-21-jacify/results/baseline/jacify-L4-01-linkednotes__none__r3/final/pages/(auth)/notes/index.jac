"""Notes list: add a note, list notes, and ask a question across them."""

import from "@jac/runtime" { Link }
import from ...components.api { add_note, list_notes, ask }

def:pub NotesIndexPage -> JsxPage {
    has notes: list[any] = [],
        title: str = "",
        body: str = "",
        error: str = "",
        question: str = "",
        answer: str = "";

    can with entry {
        refresh();
    }

    async def refresh -> None;
    async def onAdd(e: any) -> None;
    async def onAsk(e: any) -> None;

    return
        <div>
            <h1>Notes</h1>
            <form onSubmit={onAdd}>
                <input
                    placeholder="Title"
                    value={title}
                    onChange={lambda (e: any) { title = e.target.value; }}
                />
                <textarea
                    placeholder="Body"
                    value={body}
                    onChange={lambda (e: any) { body = e.target.value; }}
                />
                <button type="submit">Add note</button>
            </form>
            {(<p>{error}</p>) if error else None}
            <ul>
                {[
                    <li key={n.id}>
                        <Link to={f"/notes/{n.id}"}>{n.title}</Link>
                    </li> for n in notes
                ]}
            </ul>
            <form onSubmit={onAsk}>
                <input
                    placeholder="Question"
                    value={question}
                    onChange={lambda (e: any) { question = e.target.value; }}
                />
                <button type="submit">Ask</button>
            </form>
            {(<p>{answer}</p>) if answer else None}
        </div>;
}
