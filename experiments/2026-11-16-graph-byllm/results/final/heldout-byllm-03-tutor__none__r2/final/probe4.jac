import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=["hi"]);

obj Tutor {
    has history: list[dict[str, any]] = [];
    def chat(message: str) -> str by llm(bogus_param=123);
}

with entry {
    t = Tutor();
    print(t.chat("hello"));
}
