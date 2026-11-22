import from "@jac/runtime" { useParams }
import from catalog { TopicSummary, tagged }
import from components.topic_list { TopicList }

def:pub TagPage -> JsxPage {
    params = useParams();
    tag: str = params["tag"];

    has topics: list[TopicSummary] = [],
        loaded: bool = False;

    can with [tag] entry { load(); }

    async def load {
        loaded = False;
        topics = await tagged(tag);
        loaded = True;
    }

    empty: bool = loaded and len(topics) == 0;

    <div>
        <h1>{"Tag: " + tag}</h1>
        {empty and <p>No topics</p>}
        {not empty and <TopicList topics={topics}/>}
    </div>
}
