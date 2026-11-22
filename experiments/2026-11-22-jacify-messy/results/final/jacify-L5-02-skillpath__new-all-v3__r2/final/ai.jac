"""The two model features: planning study sessions and answering questions about the plan."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from catalog { Topic, Requires, find_topic, find_by_name }
import from paths { study_order }

obj Plan {
    has hours: int,
        sessions: list[str] = [];
}
sem Plan.hours = "Total hours of study the plan needs.";

glob plan_llm = MockLLM(outputs=[Plan(sessions=["Demo session."], hours=3) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def:pub needs_first(topic: str) -> list[str] {
    row = find_by_name(topic);
    if row is None {
        return [];
    }
    names = [t.name for t in [row ->:Requires:->]];
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}
sem needs_first = "List the names of the topics that must be learned right before a topic.";

def make_plan(name: str, summary: str, hours: int, still_to_learn: list[str]) -> Plan by plan_llm();
sem make_plan = "Plan the study sessions for learning a topic.";

def answer_question(question: str) -> str by ask_llm(tools=[needs_first]);
sem answer_question = "Answer a question about the user's learning plan.";

def:protect study_plan(topic_id: str) -> Plan | None {
    topic = find_topic(topic_id);
    if topic is None {
        return None;
    }
    still = [name for name in study_order(topic_id) if name != topic.name];
    try {
        return make_plan(topic.name, topic.summary, topic.hours, still);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return answer_question(question);
}
