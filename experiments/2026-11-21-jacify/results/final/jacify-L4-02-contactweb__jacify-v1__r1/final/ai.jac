"""The two model-backed features: a contact's brief, and questions answered from the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, find_person, neighbours }

obj Brief {
    has headline: str,
        topics: list[str];
}
sem Brief.topics = "Up to three lowercase topics to talk about.";

glob brief_llm = MockLLM(outputs=[Brief(headline="A demo brief.", topics=["demo", "people"]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo reply." for _ in range(20)]);

def write_brief(name: str, about: str, connections: list[str]) -> Brief by brief_llm();
sem write_brief = "Write a short brief about one contact.";

def:protect person_brief(person_id: str) -> Brief | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    friends = sorted([f.name for f in neighbours(p)], key=lambda (n: str) -> str { return n.lower(); });
    try {
        return write_brief(p.name, p.about, friends);
    } except OutputConversionError {
        return None;
    }
}

def:pub who_knows(name: str) -> list[str] {
    clean = name.strip().lower();
    for p in [root -->][?:Person] {
        if p.name.lower() == clean {
            return sorted([f.name for f in neighbours(p)], key=lambda (n: str) -> str { return n.lower(); });
        }
    }
    return [];
}
sem who_knows = "List the names of the people connected to the contact with this name.";

def:protect ask(question: str) -> str by ask_llm(tools=[who_knows]);
sem ask = "Answer a question about the user's contacts.";
