import from "@jac/runtime" { Link, useParams }
import from catalog { TopicSummary, tagged }

def:pub TagPage -> JsxPage {
    has topics: list[TopicSummary] = [],
        loaded: bool = False;

    params = useParams();
    tag: str = params["tag"];

    can with [tag] entry {
        loaded = False;
        load();
    }

    async def load {
        topics = await tagged(tag);
        loaded = True;
    }

    <div>
        <h1>{f"Tag: {tag}"}</h1>
        {<p>No topics</p> if loaded and not topics else None}
        <ul>
            {[<li key={t.id}>
                <Link to={f"/topics/{t.id}"}>{t.name}</Link>
                {<span> (learned)</span> if t.learned else None}
            </li> for t in topics]}
        </ul>
    </div>
}
