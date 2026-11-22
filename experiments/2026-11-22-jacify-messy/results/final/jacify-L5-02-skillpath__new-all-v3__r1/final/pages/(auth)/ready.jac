import from catalog { TopicSummary }
import from paths { ready }
import from components.topic_list { TopicList }

def:pub ReadyPage -> JsxPage {
    has items: list[TopicSummary] = [],
        loaded: bool = False;

    can with entry { load(); }

    async def load {
        loaded = False;
        items = await ready();
        loaded = True;
    }

    empty: bool = loaded and len(items) == 0;

    <div>
        <h1>Ready to learn</h1>
        {empty and <p>Nothing ready</p>}
        {not empty and <TopicList topics={items}/>}
    </div>
}
