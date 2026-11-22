import from catalog { TopicSummary, add_topic, list_topics }
import from ai { ask }
import from components.topic_list { TopicList }

def:pub TopicsPage -> JsxPage {
    has topics: list[TopicSummary] = [],
        name: str = "",
        summary: str = "",
        hoursText: str = "",
        tagsText: str = "",
        addError: str = "",
        question: str = "",
        answer: str = "";

    can with entry { load(); }

    async def load {
        topics = await list_topics();
    }

    def parseHours(raw: str) -> int {
        clean = raw.strip();
        if clean == "" {
            return 0;
        }
        if clean.isdigit() {
            return int(clean);
        }
        return -1;
    }

    def splitTags(raw: str) -> list[str] {
        return raw.split(",");
    }

    async def submitTopic(e: FormEvent) {
        e.preventDefault();
        made: TopicSummary | None = None;
        made = await add_topic(name, summary, parseHours(hoursText), splitTags(tagsText));
        if made is None {
            addError = "Could not add topic";
            return;
        }
        addError = "";
        name = "";
        summary = "";
        hoursText = "";
        tagsText = "";
        await load();
    }

    async def submitQuestion(e: FormEvent) {
        e.preventDefault();
        answer = await ask(question);
    }

    <div>
        <h1>Topics</h1>
        <form onSubmit={submitTopic}>
            <input placeholder="Name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Summary" value={summary}
                onChange={lambda (e: ChangeEvent) { summary = e.target.value; }}/>
            <input placeholder="Hours" value={hoursText}
                onChange={lambda (e: ChangeEvent) { hoursText = e.target.value; }}/>
            <input placeholder="Tags" value={tagsText}
                onChange={lambda (e: ChangeEvent) { tagsText = e.target.value; }}/>
            <button type="submit">Add topic</button>
        </form>
        {addError and <p>{addError}</p>}
        <TopicList topics={topics}/>
        <form onSubmit={submitQuestion}>
            <input placeholder="Question" value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </div>
}
