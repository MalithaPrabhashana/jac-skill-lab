import from catalog { TopicSummary, list_topics }
import from components.topic_form { TopicForm }
import from components.topic_list { TopicList }
import from components.ask_panel { AskPanel }

def:pub TopicsPage -> JsxPage {
    has topics: list[TopicSummary] = [];

    can with entry { load(); }

    async def load {
        topics = await list_topics();
    }

    <div>
        <h1>Topics</h1>
        <TopicForm onAdded={lambda { load(); }}/>
        <TopicList topics={topics}/>
        <AskPanel/>
    </div>
}
