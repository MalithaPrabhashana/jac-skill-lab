import from "@jac/runtime" { useParams }
import from catalog { TopicSummary, tagged }
import from components { TopicListView }

def:pub TagPage -> JsxPage {
    has topics: list[TopicSummary] = [],
        loaded: bool = False;

    params = useParams();
    tagName: str = params["tag"];

    can with [tagName] entry { load(); }

    async def load {
        loaded = False;
        topics = await tagged(tagName);
        loaded = True;
    }

    <div>
        <h1>{f"Tag: {tagName}"}</h1>
        {<p>No topics</p> if loaded and len(topics) == 0 else <TopicListView topics={topics}/>}
    </div>
}
