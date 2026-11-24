import from catalog { TopicSummary, add_topic, list_topics }
import from ai { ask }
import from components.topic_list { TopicList }

def parse_hours(raw: str) -> int {
    clean = raw.strip();
    if clean == "" {
        return 0;
    }
    if clean.isdigit() {
        return int(clean);
    }
    return -1;
}

def:pub TopicsPage -> JsxPage {
    has topics: list[TopicSummary] = [],
        name: str = "",
        summary: str = "",
        hours: str = "",
        tags: str = "",
        formError: str = "",
        question: str = "",
        answer: str = "";

    can with entry { load(); }

    async def load {
        topics = await list_topics();
    }

    async def submitTopic(e: FormEvent) {
        e.preventDefault();
        made: TopicSummary | None = None;
        made = await add_topic(name, summary, parse_hours(hours), tags.split(","));
        if made is None {
            formError = "Could not add topic";
            return;
        }
        formError = "";
        name = "";
        summary = "";
        hours = "";
        tags = "";
        await load();
    }

    async def submitAsk(e: FormEvent) {
        e.preventDefault();
        answer = await ask(question);
    }

    <div>
        <h1>Topics</h1>
        <form onSubmit={submitTopic}>
            <input value={name} placeholder="Name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input value={summary} placeholder="Summary"
                onChange={lambda (e: ChangeEvent) { summary = e.target.value; }}/>
            <input value={hours} placeholder="Hours"
                onChange={lambda (e: ChangeEvent) { hours = e.target.value; }}/>
            <input value={tags} placeholder="Tags"
                onChange={lambda (e: ChangeEvent) { tags = e.target.value; }}/>
            <button type="submit">Add topic</button>
        </form>
        {formError and <p>{formError}</p>}
        <TopicList topics={topics}/>
        <form onSubmit={submitAsk}>
            <input value={question} placeholder="Question"
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </div>
}
