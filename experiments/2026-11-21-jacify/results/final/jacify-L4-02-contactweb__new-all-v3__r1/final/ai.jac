"""The two model-backed features: a contact's brief, and questions answered from the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, _find, _neighbours }

obj Brief {
    has headline: str,
        topics: list[str];
}
sem Brief.topics = "Up to three lowercase topics to talk about.";

glob brief_llm = MockLLM(
    outputs=[Brief(headline="A demo brief.", topics=["demo", "people"]) for _ in range(20)]
);
glob ask_llm = MockLLM(outputs=["A demo reply." for _ in range(20)]);

def who_knows(name: str) -> list[str] {
    clean = name.strip().lower();
    for p in [root -->][?:Person] {
        if p.name.lower() == clean {
            return sorted([n.name for n in _neighbours(p)], key=lambda (n: str) -> str { return n.lower(); });
        }
    }
    return [];
}
sem who_knows = "List the names of the people connected to the contact with this name.";
sem who_knows.name = "The contact's name.";

def _write_brief(name: str, about: str, connections: list[str]) -> Brief by brief_llm();
sem _write_brief = "Write a short brief about one contact.";
sem _write_brief.name = "The contact's name.";
sem _write_brief.about = "What the user wrote about this contact.";
sem _write_brief.connections = "Names of the people this contact is connected to.";

def _answer(question: str) -> str by ask_llm(tools=[who_knows]);
sem _answer = "Answer a question about the user's contacts.";
sem _answer.question = "The question to answer.";

def:protect person_brief(person_id: str) -> Brief | None {
    p = _find(person_id);
    if p is None {
        return None;
    }
    friends = sorted([n.name for n in _neighbours(p)], key=lambda (n: str) -> str { return n.lower(); });
    try {
        return _write_brief(p.name, p.about, friends);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return _answer(question);
}
