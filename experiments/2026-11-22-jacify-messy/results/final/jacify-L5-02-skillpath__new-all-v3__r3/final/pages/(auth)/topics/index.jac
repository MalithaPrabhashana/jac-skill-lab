import from catalog { TopicSummary, list_topics, add_topic }
import from ai { ask }
import from components { TopicListView }

def parseHours(raw: str) -> int {
    clean = raw.strip();
    if clean == "" { return 0; }
    return int(clean) if clean.isdigit() else -1;
}

def splitTags(raw: str) -> list[str] {
    return raw.split(",");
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

    async def submit(e: FormEvent) {
        e.preventDefault();
        made: TopicSummary | None = None;
        made = await add_topic(name, summary, parseHours(hours), splitTags(tags));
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

    async def askSubmit(e: FormEvent) {
        e.preventDefault();
        answer = await ask(question);
    }

    <div>
        <h1>Topics</h1>
        <form onSubmit={submit}>
            <input placeholder="Name" value={name} onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Summary" value={summary} onChange={lambda (e: ChangeEvent) { summary = e.target.value; }}/>
            <input placeholder="Hours" value={hours} onChange={lambda (e: ChangeEvent) { hours = e.target.value; }}/>
            <input placeholder="Tags" value={tags} onChange={lambda (e: ChangeEvent) { tags = e.target.value; }}/>
            <button type="submit">Add topic</button>
        </form>
        {formError and <p>{formError}</p>}
        <TopicListView topics={topics}/>
        <form onSubmit={askSubmit}>
            <input placeholder="Question" value={question} onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </div>
}
