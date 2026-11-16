import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=["Hello there!", "Bonjour!"]);

obj Tutor {
    has language: str;
    has level: str;
    has history: list[dict[str, any]] = [];

    def chat(message: str) -> str by llm();
}

with entry {
    t = Tutor(language="French", level="BEGINNER");
    r1 = t.chat("Hi");
    print(r1);
    print(t.history);
    r2 = t.chat("How are you?");
    print(r2);
    print(t.history);
}
