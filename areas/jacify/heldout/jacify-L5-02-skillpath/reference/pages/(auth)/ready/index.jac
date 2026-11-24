import from "@jac/runtime" { Link }
import from paths { ready }
import from catalog { TopicSummary }

def:pub ReadyPage -> JsxPage {
    has topics: list[TopicSummary] = [],
        loaded: bool = False;

    can with entry {
        load();
    }

    async def load {
        topics = await ready();
        loaded = True;
    }

    <div>
        <h1>Ready to learn</h1>
        {<p>Nothing ready</p> if loaded and not topics else None}
        <ul>
            {[<li key={t.id}><Link to={f"/topics/{t.id}"}>{t.name}</Link></li> for t in topics]}
        </ul>
    </div>
}
