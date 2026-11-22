import from "@jac/runtime" { Link }
import from store { PersonSummary, add_person, list_people }
import from ai { ask }

def:pub PeoplePage -> JsxPage {
    has people: list[PersonSummary] = [],
        name: str = "",
        headline: str = "",
        skills: str = "",
        addError: str = "",
        question: str = "",
        answer: str = "";

    can with entry { load(); }

    async def load {
        people = await list_people();
    }

    async def addPerson(e: FormEvent) {
        e.preventDefault();
        made: PersonSummary | None = None;
        made = await add_person(name, headline, skills.split(","));
        if made is None {
            addError = "Could not add person";
            return;
        }
        addError = "";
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
        <h1>People</h1>
        <form onSubmit={addPerson}>
            <input type="text" value={name} placeholder="Name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input type="text" value={headline} placeholder="Headline"
                onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
            <input type="text" value={skills} placeholder="Skills"
                onChange={lambda (e: ChangeEvent) { skills = e.target.value; }}/>
            <button type="submit">Add person</button>
        </form>
        {addError and <p>{addError}</p>}
        <ul>
            {[
                <li key={p.id}><Link to={"/people/" + p.id}>{p.name}</Link></li>
                for p in people
            ]}
        </ul>
        <form onSubmit={askQuestion}>
            <input type="text" value={question} placeholder="Question"
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </div>
}
