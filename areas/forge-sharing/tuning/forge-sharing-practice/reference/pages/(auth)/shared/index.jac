import from "@jac/runtime" { Link }
import from store { DocSummary, shared_with_me }

def:pub SharedPage -> JsxPage {
    has docs: list[DocSummary] = [];

    can with entry {
        load();
    }

    async def load {
        docs = await shared_with_me();
    }

    <div>
        <h1>Shared with me</h1>
        <ul>
            {[<li key={d.id}><Link to={f"/shared/{d.id}"}>{d.title}</Link></li> for d in docs]}
        </ul>
        {<p>Nothing has been shared with you yet.</p> if not docs else None}
    </div>
}
