import from "@jac/runtime" { Link }
import from store { PersonSummary, add_person, list_people }

def:pub PeoplePage -> JsxPage {
    has people: list[PersonSummary] = [],
        name: str = "",
        about: str = "",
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
        made = await add_person(name, about);
        if made is None {
            error = "Could not add person";
            return;
        }
        error = "";
        name = "";
        about = "";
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
        <h1>My people</h1>
        <form onSubmit={add}>
            <input
                value={name}
                placeholder="Name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
            />
            <textarea
                value={about}
                placeholder="About"
                onChange={lambda (e: ChangeEvent) { about = e.target.value; }}
            />
            <button type="submit">Add person</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={p.id}><Link to={f"/people/{p.id}"}>{p.name}</Link></li> for p in people]}
        </ul>
        <form onSubmit={send}>
            <input
                value={question}
                placeholder="Question"
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {<p>{reply}</p> if reply else None}
    </div>
}
