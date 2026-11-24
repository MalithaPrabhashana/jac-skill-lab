import from "@jac/runtime" { useParams }
import from catalog { TopicSummary, tagged }
import from components.topic_list { TopicList }

def:pub TagPage -> JsxPage {
    has topics: list[TopicSummary] = [],
        loaded: bool = False;

    params = useParams();
    tag: str = params["tag"];

    can with [tag] entry { load(); }

    async def load {
        loaded = False;
        topics = await tagged(tag);
        loaded = True;
    }

    <div>
        <h1>{"Tag: " + tag}</h1>
        {<p>No topics</p> if (loaded and len(topics) == 0) else <TopicList topics={topics}/>}
    </div>
}
