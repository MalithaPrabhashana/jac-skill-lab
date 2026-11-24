import from "@jac/runtime" { Link }
import from store { PersonSummary, add_person, list_people }

def:pub PeoplePage -> JsxPage {
    has people: list[PersonSummary] = [],
        name: str = "",
        headline: str = "",
        skills: str = "",
        error: str = "",
        question: str = "",
        reply: str = "";

    can with entry {
        load();
    }

    async def load {
        people = await list_people();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: PersonSummary | None = None;
        made = await add_person(name, headline, skills.split(","));
        if made is None {
            error = "Could not add person";
            return;
        }
        error = "";
        name = "";
        headline = "";
        skills = "";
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
        <h1>People</h1>
        <form onSubmit={add}>
            <input value={name} placeholder="Name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }} />
            <input value={headline} placeholder="Headline"
                onChange={lambda (e: ChangeEvent) { headline = e.target.value; }} />
            <input value={skills} placeholder="Skills"
                onChange={lambda (e: ChangeEvent) { skills = e.target.value; }} />
            <button type="submit">Add person</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={p.id}><Link to={f"/people/{p.id}"}>{p.name}</Link></li> for p in people]}
        </ul>
        <form onSubmit={send}>
            <input value={question} placeholder="Question"
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }} />
            <button type="submit">Ask</button>
        </form>
        {<p>{reply}</p> if reply else None}
    </div>
}
