import from catalog { TopicSummary, list_topics, add_topic }
import from ai { ask }
import from components.views { TopicListView }

def parse_hours(raw: str) -> int {
    clean = raw.strip();
    if clean == "" {
        return 0;
    }
    return int(clean) if clean.isdigit() else -1;
}

def:pub TopicsPage -> JsxPage {
    has topics: list[TopicSummary] = [],
        name: str = "",
        summary: str = "",
        hours: str = "",
        tags: str = "",
        error: str = "",
        question: str = "",
        answer: str = "";

    can with entry { load(); }

    async def load {
        topics = await list_topics();
    }

    async def addTopic(e: FormEvent) {
        e.preventDefault();
        made: TopicSummary | None = None;
        made = await add_topic(name, summary, parse_hours(hours), tags.split(","));
        if made is None {
            error = "Could not add topic";
            return;
        }
        error = "";
        name = "";
        summary = "";
        hours = "";
        tags = "";
        await load();
    }

    async def askQuestion(e: FormEvent) {
        e.preventDefault();
        answer = await ask(question);
    }

    <div>
        <h1>Topics</h1>
        <form onSubmit={addTopic}>
            <input placeholder="Name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Summary" value={summary}
                onChange={lambda (e: ChangeEvent) { summary = e.target.value; }}/>
            <input placeholder="Hours" value={hours}
                onChange={lambda (e: ChangeEvent) { hours = e.target.value; }}/>
            <input placeholder="Tags" value={tags}
                onChange={lambda (e: ChangeEvent) { tags = e.target.value; }}/>
            <button type="submit">Add topic</button>
        </form>
        {error and <p>{error}</p>}
        <TopicListView topics={topics}/>
        <form onSubmit={askQuestion}>
            <input placeholder="Question" value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </div>
}
