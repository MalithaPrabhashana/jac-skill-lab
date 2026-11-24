import from store {
    Person, Knows, PersonSummary, PersonView, Suggestion, add_person, list_people, get_person,
    remove_person, connect, disconnect, suggestions, intro_path
}
import from ai { Brief, person_brief, ask }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
