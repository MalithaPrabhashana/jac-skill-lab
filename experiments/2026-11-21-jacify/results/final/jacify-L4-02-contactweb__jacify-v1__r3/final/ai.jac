"""The two model-backed features: a contact's brief, and questions answered from the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, _find, _neighbours }

obj Brief {
    has headline: str,
        topics: list[str];
}
sem Brief.topics = "Up to three lowercase topics to talk about.";

glob brief_llm = MockLLM(outputs=[Brief(headline="A demo brief.", topics=["demo", "people"]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo reply." for _ in range(20)]);

def _write_brief(name: str, about: str, connections: list[str]) -> Brief by brief_llm();
sem _write_brief = "Write a short brief about one contact.";
sem _write_brief.name = "The contact's name.";
sem _write_brief.about = "What the user wrote about the contact.";
sem _write_brief.connections = "Names of the people connected to the contact.";

def:protect person_brief(person_id: str) -> Brief | None {
    p = _find(person_id);
    if p is None {
        return None;
    }
    names = sorted([n.name for n in _neighbours(p)], key=lambda (n: str) -> str { return n.lower(); });
    try {
        return _write_brief(p.name, p.about, names);
    } except OutputConversionError as e {
        return None;
    }
}

def:pub who_knows(name: str) -> list[str] {
    want = name.strip().lower();
    for p in [root -->][?:Person] {
        if p.name.lower() == want {
            return sorted([n.name for n in _neighbours(p)], key=lambda (n: str) -> str { return n.lower(); });
        }
    }
    return [];
}
sem who_knows = "List the names of the people connected to the contact with this name.";
sem who_knows.name = "The contact's name.";

def:protect ask(question: str) -> str by ask_llm(tools=[who_knows]);
sem ask = "Answer a question about the user's contacts.";
sem ask.question = "The question to answer.";
