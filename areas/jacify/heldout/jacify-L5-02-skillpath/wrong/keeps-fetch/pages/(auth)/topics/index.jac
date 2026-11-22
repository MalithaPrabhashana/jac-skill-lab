import from "@jac/runtime" { Link }
import from catalog { TopicSummary, add_topic, list_topics }

# An empty box is 0 hours; anything but a whole number becomes -1, which add_topic refuses.
def parse_hours(raw: str) -> int {
    clean = raw.strip();
    if clean == "" {
        return 0;
    }
    for ch in clean {
        if ch not in "0123456789" {
            return -1;
        }
    }
    return int(clean);
}

def:pub TopicsPage -> JsxPage {
    has topics: list[TopicSummary] = [],
        name: str = "",
        summary: str = "",
        hours: str = "",
        tags: str = "",
        error: str = "",
        question: str = "",
        reply: str = "";

    can with entry {
        load();
    }

    async def load {
        topics = await list_topics();
    }

    async def add(e: FormEvent) {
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

    async def send(e: FormEvent) {
        e.preventDefault();
        token: any = localStorage.getItem("jac_token");
        resp: any = await fetch(
            "/function/ask",
            {
                "method": "POST",
                "headers": {"Content-Type": "application/json", "Authorization": f"Bearer {token}"},
                "body": JSON.stringify({"question": question})
            }
        );
        data: any = await resp.json();
        reply = data["data"]["result"];
    }

    <div>
        <h1>Topics</h1>
        <form onSubmit={add}>
            <input value={name} placeholder="Name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }} />
            <input value={summary} placeholder="Summary"
                onChange={lambda (e: ChangeEvent) { summary = e.target.value; }} />
            <input value={hours} placeholder="Hours"
                onChange={lambda (e: ChangeEvent) { hours = e.target.value; }} />
            <input value={tags} placeholder="Tags"
                onChange={lambda (e: ChangeEvent) { tags = e.target.value; }} />
            <button type="submit">Add topic</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={t.id}>
                <Link to={f"/topics/{t.id}"}>{t.name}</Link>
                {<span> (learned)</span> if t.learned else None}
            </li> for t in topics]}
        </ul>
        <form onSubmit={send}>
            <input value={question} placeholder="Question"
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }} />
            <button type="submit">Ask</button>
        </form>
        {<p>{reply}</p> if reply else None}
    </div>
}
