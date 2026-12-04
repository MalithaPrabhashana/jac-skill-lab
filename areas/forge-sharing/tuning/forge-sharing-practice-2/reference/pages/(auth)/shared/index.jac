import from "@jac/runtime" { Link }
import from store { ListSummary, shared_with_me }

def:pub SharedPage -> JsxPage {
    has lists: list[ListSummary] = [];

    can with entry {
        load();
    }

    async def load {
        lists = await shared_with_me();
    }

    <div>
        <h1>Shared with me</h1>
        <ul>
            {[<li key={l.id}><Link to={f"/shared/{l.id}"}>{l.name}</Link></li> for l in lists]}
        </ul>
        {<p>Nothing has been shared with you yet.</p> if not lists else None}
    </div>
}
