import from "@jac/runtime" { Link }
import from store { PersonSummary, list_people, add_person }
import from ai { ask }

def:pub PeoplePage -> JsxPage {
    has people: list[PersonSummary] = [],
        name: str = "",
        about: str = "",
        error: str = "",
        question: str = "",
        reply: str = "";

    can with entry { load(); }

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
        reply = await ask(question);
    }

    <div>
        <h1>My people</h1>
        <form onSubmit={add}>
            <input placeholder="Name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <textarea placeholder="About" value={about}
                onChange={lambda (e: ChangeEvent) { about = e.target.value; }}/>
            <button type="submit">Add person</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={p.id}>
                    <Link to={"/people/" + p.id}>{p.name}</Link>
                </li>
                for p in people
            ]}
        </ul>
        <form onSubmit={send}>
            <input placeholder="Question" value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {reply and <p>{reply}</p>}
    </div>
}
