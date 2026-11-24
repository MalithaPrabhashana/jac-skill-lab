"""Pronet - /people."""

import from "@jac/runtime" { Link }
import from store { PersonSummary, add_person, list_people }
import from ai { ask }
import from ....components.NavBar { NavBar }

def:pub PeoplePage() -> JsxPage {
    has name: str = "";
    has headline: str = "";
    has skills: str = "";
    has people: list[PersonSummary] = [];
    has error: str = "";
    has question: str = "";
    has answer: str = "";

    async def load_people() {
        result: list[PersonSummary] = [];
        result = await list_people();
        people = result;
    }

    can with entry {
        load_people();
    }

    def handle_name(e: ChangeEvent) {
        name = e.target.value;
    }

    def handle_headline(e: ChangeEvent) {
        headline = e.target.value;
    }

    def handle_skills(e: ChangeEvent) {
        skills = e.target.value;
    }

    def handle_question(e: ChangeEvent) {
        question = e.target.value;
    }

    async def handle_add() {
        skill_list = skills.split(",");
        created: PersonSummary | None = None;
        created = await add_person(name, headline, skill_list);
        if created is None {
            error = "Could not add person";
        } else {
            error = "";
            name = "";
            headline = "";
            skills = "";
            await load_people();
        }
    }

    async def handle_ask() {
        result: str = "";
        result = await ask(question);
        answer = result;
    }

    <div>
        <NavBar />
        <div>
            <input placeholder="Name" value={name} onChange={handle_name} />
            <input placeholder="Headline" value={headline} onChange={handle_headline} />
            <input placeholder="Skills" value={skills} onChange={handle_skills} />
            <button onClick={handle_add}>Add person</button>
        </div>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={p.id}><Link to={f"/people/{p.id}"}>{p.name}</Link></li>
                for p in people
            ]}
        </ul>
        <div>
            <input placeholder="Question" value={question} onChange={handle_question} />
            <button onClick={handle_ask}>Ask</button>
            {answer and <p>{answer}</p>}
        </div>
    </div>
}
