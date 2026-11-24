"""HTTP API and pages for the contact-web app."""

import from store { Person, PersonSummary, PersonView, Suggestion, add_person, list_people,
                    get_person, remove_person, connect, disconnect, suggestions, intro_path }
import from ai { Brief, person_brief, ask, who_knows }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
