"""The two model-backed features: a study plan, and questions answered from the learning plan."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from catalog { q, row, many, needs_ids, lower_name, owner }
import from paths { study_order }

obj Plan {
    has sessions: list[str] = [],
        hours: int = 0;
}

sem Plan.hours = "Total hours of study the plan needs.";

glob plan_llm = MockLLM(outputs=[Plan(sessions=["Demo session."], hours=3) for _ in range(50)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(50)]);

def make_plan(name: str, summary: str, hours: int, still_to_learn: list[str]) -> Plan by plan_llm();

sem make_plan = "Plan the study sessions for learning a topic.";

def needs_first(topic: str) -> list[str] {
    rows = q("SELECT id FROM topics WHERE owner = ? AND lower(name) = ?", (owner(), topic.strip().lower()));
    if len(rows) == 0 {
        return [];
    }
    return [x[1] for x in sorted(many(needs_ids(rows[0][0])), key=lower_name)];
}

sem needs_first = "List the names of the topics that must be learned right before a topic.";

def answer(question: str) -> str by ask_llm(tools=[needs_first]);

sem answer = "Answer a question about the user's learning plan.";

def:protect study_plan(topic_id: str) -> Plan | None {
    t = row(topic_id);
    if t is None {
        return None;
    }
    still = [n for n in study_order(topic_id) if n != t[1]];
    try {
        return make_plan(t[1], t[2], t[3], still);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return answer(question);
}
