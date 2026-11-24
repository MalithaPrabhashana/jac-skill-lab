import from "@jac/runtime" { Link }
import from store { PersonSummary, add_person, list_people }
import from ai { ask }

def:pub PeoplePage -> JsxPage {
    has name: str = "",
        headline: str = "",
        skills_text: str = "",
        error_msg: str = "",
        people: list[PersonSummary] = [],
        question: str = "",
        answer: str = "";

    async def load_people {
        result: list[PersonSummary] = [];
        result = await list_people();
        people = result;
    }

    can with entry {
        load_people();
    }

    async def handle_add {
        skills = [s.strip() for s in skills_text.split(",")];
        summary: PersonSummary | None = None;
        summary = await add_person(name, headline, skills);
        if summary is None {
            error_msg = "Could not add person";
        } else {
            error_msg = "";
            name = "";
            headline = "";
            skills_text = "";
            await load_people();
        }
    }

    async def handle_ask {
        result: str = "";
        result = await ask(question);
        answer = result;
    }

    <div>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handle_add(); }}>
            <input
                placeholder="Name"
                value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
            />
            <input
                placeholder="Headline"
                value={headline}
                onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}
            />
            <input
                placeholder="Skills"
                value={skills_text}
                onChange={lambda (e: ChangeEvent) { skills_text = e.target.value; }}
            />
            <button type="submit">Add person</button>
        </form>
        {error_msg and <p>{error_msg}</p>}
        <ul>
            {[
                <li key={p.id}><Link to={f"/people/{p.id}"}>{p.name}</Link></li> for p in people
            ]}
        </ul>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handle_ask(); }}>
            <input
                placeholder="Question"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </div>
}
