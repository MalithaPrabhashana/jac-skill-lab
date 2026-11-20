import from jaclang.byllm.lib { MockLLM, MockToolCall, OutputConversionError }

enum Priority { LOW, HIGH }
obj Triage { has priority: Priority; has summary: str; has owner: str | None = None; }
sem Triage.summary = "One sentence, under 20 words.";

# offline model, declared after the types its outputs use; a real one is Model(model_name="gpt-4o")
glob llm = MockLLM(outputs=[Triage(priority=Priority.LOW, summary="A demo.") for _ in range(20)]);

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";

def:protect demo(ticket: str) -> str {
    return triage(ticket).summary;
}
