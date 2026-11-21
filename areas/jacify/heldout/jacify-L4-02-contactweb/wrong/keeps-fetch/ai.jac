"""The two model-backed features: a contact's brief, and questions answered from the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { find_person, find_by_name, friend_names }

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
    p = find_by_name(name);
    return [] if p is None else friend_names(p);
}

sem who_knows = "List the names of the people connected to the contact with this name.";

def answer(question: str) -> str by ask_llm(tools=[who_knows]);

sem answer = "Answer a question about the user's contacts.";

def:protect person_brief(person_id: str) -> Brief | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    try {
        return write_brief(p.name, p.about, friend_names(p));
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return answer(question);
}
