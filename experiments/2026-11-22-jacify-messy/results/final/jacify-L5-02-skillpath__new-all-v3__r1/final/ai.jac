"""The two model features: planning study sessions and answering questions about the plan."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from catalog { Topic, Requires, find_topic }
import from paths { study_order }

obj Plan {
    has hours: int;
    has sessions: list[str] = [];
}
sem Plan.hours = "Total hours of study the plan needs.";

# Demo models: one per feature, so each can be told apart and swapped out in tests.
glob plan_llm = MockLLM(outputs=[Plan(sessions=["Demo session."], hours=3) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def plan_for(name: str, summary: str, hours: int, still_to_learn: list[str]) -> Plan by plan_llm();
sem plan_for = "Plan the study sessions for learning a topic.";

def:pub needs_first(topic: str) -> list[str] {
    want = topic.strip().lower();
    for t in [root -->][?:Topic] {
        if t.name.lower() == want {
            names = [r.name for r in [t ->:Requires:->]];
            return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
        }
    }
    return [];
}
sem needs_first = "List the names of the topics that must be learned right before a topic.";
sem needs_first.topic = "The name of the topic.";

def:protect ask(question: str) -> str by ask_llm(tools=[needs_first]);
sem ask = "Answer a question about the user's learning plan.";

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
