"""The two model-backed features: a contact's brief, and questions answered from the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, Connected, get_person }

obj Brief {
    has headline: str,
        topics: list[str];
}
sem Brief.topics = "Up to three lowercase topics to talk about.";

glob brief_llm = MockLLM(outputs=[Brief(headline="A demo brief.", topics=["demo", "people"]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo reply." for _ in range(20)]);

def _brief_from(name: str, about: str, connections: list[str]) -> Brief by brief_llm();
sem _brief_from = "Write a short brief about one contact.";

def:protect person_brief(person_id: str) -> Brief | None {
    view = get_person(person_id);
    if view is None { return None; }
    friends = sorted([c.name for c in view.connections], key=str.lower);
    try {
        return _brief_from(view.name, view.about, friends);
    } except OutputConversionError {
        return None;
    }
}

def:pub who_knows(name: str) -> list[str] {
    want = name.strip().lower();
    for p in [root -->][?:Person] {
        if p.name.lower() == want {
            return sorted([n.name for n in [p ->:Connected:->]], key=str.lower);
        }
    }
    return [];
}
sem who_knows = "List the names of the people connected to the contact with this name.";

def:protect ask(question: str) -> str by ask_llm(tools=[who_knows]);
sem ask = "Answer a question about the user's contacts.";
