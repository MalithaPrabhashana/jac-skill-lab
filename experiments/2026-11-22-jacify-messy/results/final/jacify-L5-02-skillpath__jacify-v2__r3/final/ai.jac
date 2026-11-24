"""The two model features: planning study sessions and answering questions."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from catalog { find_topic }
import from paths { study_order, needs_first }

obj Plan {
    has sessions: list[str] = [];
    has hours: int = 0;
}
sem Plan.hours = "Total hours of study the plan needs.";

glob plan_llm: MockLLM = MockLLM(outputs=[Plan(sessions=["Demo session."], hours=3) for i in range(20)]);
glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for i in range(20)]);

def plan_study(name: str, summary: str, topic_hours: int, still_to_learn: list[str]) -> Plan by plan_llm();
sem plan_study = "Plan the study sessions for learning a topic.";

def ask_question(question: str) -> str by ask_llm(tools=[needs_first]);
sem ask_question = "Answer a question about the user's learning plan.";

def:protect study_plan(topic_id: str) -> Plan | None {
    topic = find_topic(topic_id);
    if topic is None {
        return None;
    }
    order = study_order(topic_id);
    still = [n for n in order if n != topic.name];
    try {
        return plan_study(topic.name, topic.summary, topic.hours, still);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return ask_question(question);
}
