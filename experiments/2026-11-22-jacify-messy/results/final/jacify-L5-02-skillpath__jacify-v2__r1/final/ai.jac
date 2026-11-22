"""The two model features: planning study sessions and answering questions."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from catalog { find_topic }
import from paths { study_order, needs_first }

obj Plan {
    has sessions: list[str] = [],
        hours: int = 0;
}
sem Plan.hours = "Total hours of study the plan needs.";

glob plan_llm: MockLLM = MockLLM(outputs=[Plan(sessions=["Demo session."], hours=3) for _ in range(20)]);
glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def _plan_study(topic_name: str, topic_summary: str, topic_hours: int, still_to_learn: list[str]) -> Plan by plan_llm();
sem _plan_study = "Plan the study sessions for learning a topic.";

def _answer(question: str) -> str by ask_llm(tools=[needs_first]);
sem _answer = "Answer a question about the user's learning plan.";

def:protect study_plan(topic_id: str) -> Plan | None {
    topic = find_topic(topic_id);
    if topic is None {
        return None;
    }
    still: list[str] = [];
    for name in study_order(topic_id) {
        if name != topic.name {
            still.append(name);
        }
    }
    try {
        return _plan_study(topic.name, topic.summary, topic.hours, still);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return _answer(question);
}
