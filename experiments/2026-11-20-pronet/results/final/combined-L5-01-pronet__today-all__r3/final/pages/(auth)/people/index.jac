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

    can with entry { loadPeople(); }

    async def loadPeople {
        people = await list_people();
    }

    async def handleAdd {
        skillList = skills.split(",");
        result = await add_person(name, headline, skillList);
        if result is None {
            addError = "Could not add person";
        } else {
            addError = "";
            name = "";
            headline = "";
            skills = "";
            await loadPeople();
        }
    }

    async def handleAsk {
        answer = await ask(question);
    }

    <div>
        <form>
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
                value={skills}
                onChange={lambda (e: ChangeEvent) { skills = e.target.value; }}
            />
            <button type="button" onClick={handleAdd}>Add person</button>
        </form>
        {if addError { <p>{addError}</p> }}
        <ul>
            {for p in people {
                <li key={p.id}><Link to={f"/people/{p.id}"}>{p.name}</Link></li>
            }}
        </ul>
        <form>
            <input
                placeholder="Question"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="button" onClick={handleAsk}>Ask</button>
        </form>
        {if answer { <p>{answer}</p> }}
    </div>
}
