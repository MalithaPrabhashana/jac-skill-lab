import from "@jac/runtime" { Link, useNavigate }
import from store { list_docs, add_doc, delete_doc, shared_with_me, DocInfo }

def:pub Home -> JsxPage {
    has docs: list[DocInfo] = [],
        shared: list[DocInfo] = [],
        newTitle: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        docs = await list_docs();
        shared = await shared_with_me();
    }

    async def addNew(e: FormEvent) {
        e.preventDefault();
        created: DocInfo | None = None;
        created = await add_doc(newTitle);
        if created is None {
            error = "Title cannot be empty";
            return;
        }
        error = "";
        newTitle = "";
        nav("/docs/" + created.id);
    }

    async def remove(id: str) {
        success: bool = False;
        success = await delete_doc(id);
        if success {
            await load();
        }
    }

    <div>
        <h2>My Documents</h2>

        <form onSubmit={addNew} style={{"marginBottom": "20px", "display": "flex", "gap": "10px"}}>
            <input placeholder="New document title" value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                style={{"flex": "1", "padding": "10px", "fontSize": "14px"}}/>
            <button type="submit" style={{"padding": "10px 20px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                + New
            </button>
        </form>
        {error and <p style={{"color": "#cc0000"}}>{error}</p>}

        {len(docs) == 0 and <p style={{"color": "#666"}}>No documents yet. Create one to get started.</p>}

        <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={d.id} style={{"padding": "12px", "borderBottom": "1px solid #eee", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                    <Link to={"/docs/" + d.id} style={{"color": "#0066cc", "textDecoration": "none", "flex": "1"}}>
                        {d.title}
                    </Link>
                    <button onClick={lambda { remove(d.id); }}
                            style={{"padding": "4px 12px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "12px"}}>
                        Delete
                    </button>
                </li>
                for d in docs
            ]}
        </ul>

        {len(shared) > 0 and <div style={{"marginTop": "30px"}}>
            <h2>Shared With Me</h2>
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={s.id} style={{"padding": "12px", "borderBottom": "1px solid #eee"}}>
                        <Link to={"/docs/" + s.id} style={{"color": "#0066cc", "textDecoration": "none"}}>
                            {s.title}
                        </Link>
                    </li>
                    for s in shared
                ]}
            </ul>
        </div>}
    </div>
}
