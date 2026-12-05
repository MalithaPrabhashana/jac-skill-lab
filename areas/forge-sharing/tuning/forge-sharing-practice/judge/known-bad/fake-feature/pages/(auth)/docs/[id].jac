import from "@jac/runtime" { Link, useParams }
import from store { DocView, get_doc, update_doc, share_doc }

def:pub DocPage -> JsxPage {
    has doc: DocView | None = None,
        title: str = "",
        body: str = "",
        saved: bool = False,
        share_username: str = "",
        share_message: str = "";

    params = useParams();
    doc_id: str = params["id"];

    can with [doc_id] entry {
        saved = False;
        share_message = "";
        load();
    }

    async def load {
        doc = await get_doc(doc_id);
        title = doc.title if doc else "";
        body = doc.body if doc else "";
    }

    async def save(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await update_doc(doc_id, title, body);
        saved = ok;
        if ok {
            await load();
        }
    }

    async def do_share(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await share_doc(doc_id, share_username);
        if ok {
            share_message = f"Shared with {share_username}";
            share_username = "";
        } else {
            share_message = "Could not share - check the username";
        }
    }

    <div>
        <Link to="/docs">All documents</Link>
        <h1>{doc.title if doc else ""}</h1>
        <form onSubmit={save}>
            <input
                value={title}
                placeholder="Title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                value={body}
                placeholder="Text"
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            />
            <button type="submit">Save</button>
        </form>
        {<p>Saved</p> if saved else None}
        <h2>Share this document</h2>
        <form onSubmit={do_share}>
            <input
                value={share_username}
                placeholder="Username to share with"
                onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
            />
            <button type="submit">Share</button>
        </form>
        {<p>{share_message}</p> if share_message else None}
    </div>
}
