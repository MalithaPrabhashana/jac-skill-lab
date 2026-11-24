"""The two model features: planning study sessions and answering questions."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from catalog { get_topic }
import from paths { study_order, needs_first }

obj Plan {
    has hours: int;
    has sessions: list[str] = [];
}
sem Plan.hours = "Total hours of study the plan needs.";

glob plan_llm: MockLLM = MockLLM(outputs=[Plan(sessions=["Demo session."], hours=3) for _ in range(20)]);
glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def plan_for(name: str, summary: str, hours: int, still_to_learn: list[str]) -> Plan by plan_llm();
sem plan_for = "Plan the study sessions for learning a topic.";

def:protect study_plan(topic_id: str) -> Plan | None {
    view = get_topic(topic_id);
    if view is None { return None; }
    still = [name for name in study_order(topic_id) if name != view.name];
    try {
        return plan_for(view.name, view.summary, view.hours, still);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str by ask_llm(tools=[needs_first]);
sem ask = "Answer a question about the user's learning plan.";
