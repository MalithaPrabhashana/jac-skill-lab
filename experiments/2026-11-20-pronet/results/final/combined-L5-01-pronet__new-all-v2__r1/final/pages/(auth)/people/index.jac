import from "@jac/runtime" { Link, useNavigate, jacIsLoggedIn }
import from store { PersonSummary, list_people, add_person }
import from ai { ask }

def:pub PeoplePage -> JsxPage {
    has people: list[PersonSummary] = [],
        name: str = "",
        headline: str = "",
        skills: str = "",
        error: str = "",
        question: str = "",
        answer: str = "";

    nav = useNavigate();
    loggedIn: bool = jacIsLoggedIn();

    can with entry {
        if not loggedIn {
            nav("/login");
            return;
        }
        load();
    }

    async def load {
        people = await list_people();
    }

    async def addPerson(e: FormEvent) {
        e.preventDefault();
        skill_list = [s for s in skills.split(",")];
        made: PersonSummary | None = None;
        made = await add_person(name, headline, skill_list);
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

    async def askQuestion(e: FormEvent) {
        e.preventDefault();
        answer = await ask(question);
    }

    <div>
        {loggedIn and
            <div>
                <form onSubmit={addPerson}>
                    <input placeholder="Name" value={name}
                        onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
                    <input placeholder="Headline" value={headline}
                        onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
                    <input placeholder="Skills" value={skills}
                        onChange={lambda (e: ChangeEvent) { skills = e.target.value; }}/>
                    <button type="submit">Add person</button>
                </form>
                {error and <p>{error}</p>}
                <ul>
                    {[
                        <li key={p.id}><Link to={"/people/" + p.id}>{p.name}</Link></li>
                        for p in people
                    ]}
                </ul>
                <form onSubmit={askQuestion}>
                    <input placeholder="Question" value={question}
                        onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
                    <button type="submit">Ask</button>
                </form>
                <p>{answer}</p>
            </div>
        }
    </div>
}
