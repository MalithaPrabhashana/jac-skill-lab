import from store { PersonSummary, list_people }
import from components.personForm { PersonForm }
import from components.personList { PersonList }
import from components.askPanel { AskPanel }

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
