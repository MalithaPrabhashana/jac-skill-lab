import from store { PersonSummary, list_people }
import from components.person_form { PersonForm }
import from components.person_list { PersonList }
import from components.ask_panel { AskPanel }

def:pub PeoplePage -> JsxPage {
    has people: list[PersonSummary] = [];

    can with entry { load(); }

    async def load {
        people = await list_people();
    }

    <div>
        <h1>People</h1>
        <PersonForm onAdded={lambda { load(); }}/>
        <PersonList people={people}/>
        <AskPanel/>
    </div>
}
