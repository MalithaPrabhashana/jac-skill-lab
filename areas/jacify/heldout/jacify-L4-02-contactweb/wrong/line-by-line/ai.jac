"""The two model-backed features: a contact's brief, and questions answered from the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { get_person, list_people }

obj Brief {
    has headline: str = "",
        topics: list[str] = [];
}

sem Brief.topics = "Up to three lowercase topics to talk about.";

glob brief_llm = MockLLM(
    outputs=[Brief(headline="A demo brief.", topics=["demo", "people"]) for _ in range(50)]
);
glob ask_llm = MockLLM(outputs=["A demo reply." for _ in range(50)]);

def write_brief(name: str, about: str, connections: list[str]) -> Brief by brief_llm();

sem write_brief = "Write a short brief about one contact.";

def who_knows(name: str) -> list[str] {
    want = name.strip().lower();
    for s in list_people() {
        if s.name.lower() == want {
            v = get_person(s.id);
            return [] if v is None else [c.name for c in v.connections];
        }
    }
    return [];
}

sem who_knows = "List the names of the people connected to the contact with this name.";

def answer(question: str) -> str by ask_llm(tools=[who_knows]);

sem answer = "Answer a question about the user's contacts.";

def:protect person_brief(person_id: str) -> Brief | None {
    v = get_person(person_id);
    if v is None {
        return None;
    }
    try {
        return write_brief(v.name, v.about, [c.name for c in v.connections]);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return answer(question);
}
