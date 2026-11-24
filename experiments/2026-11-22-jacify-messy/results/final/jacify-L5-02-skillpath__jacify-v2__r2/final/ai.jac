"""The two model features: planning study sessions and answering questions."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from catalog { Topic, find_topic, find_topic_by_name, requires_of }
import from paths { study_order }

obj Plan {
    has sessions: list[str] = [];
    has hours: int = 0;
}
sem Plan.hours = "Total hours of study the plan needs.";

# Demo-mode models, one per feature; tests swap these out by name before calling.
glob plan_llm: MockLLM = MockLLM(outputs=[Plan(sessions=["Demo session."], hours=3) for i in range(20)]);
glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for i in range(20)]);

def needs_first(topic: str) -> list[str] {
    row = find_topic_by_name(topic);
    if row is None {
        return [];
    }
    found = requires_of(row);
    ordered = sorted(found, key=lambda (t: Topic) -> str { return t.name.lower(); });
    return [t.name for t in ordered];
}
sem needs_first = "List the names of the topics that must be learned right before a topic.";
sem needs_first.topic = "The name of the topic.";

def plan_for(name: str, summary: str, hours: int, still_to_learn: list[str]) -> Plan by plan_llm();
sem plan_for = "Plan the study sessions for learning a topic.";

def:protect study_plan(topic_id: str) -> Plan | None {
    topic = find_topic(topic_id);
    if topic is None {
        return None;
    }
    still = [name for name in study_order(topic_id) if name != topic.name];
    try {
        return plan_for(topic.name, topic.summary, topic.hours, still);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str by ask_llm(tools=[needs_first]);
sem ask = "Answer a question about the user's learning plan.";
