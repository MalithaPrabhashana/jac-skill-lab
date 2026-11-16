import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=["r1", "r2", "r3"]);

obj Tutor {
    has history: list[dict[str, any]] = [];
    def chat(message: str) -> str by llm();
}

sem Tutor.history = "running conversation history, list of {role, content} turns";

with entry {
    t = Tutor();
    t.chat("hi");
    print("after1", len(t.history), t.history);
    t.chat("bye");
    print("after2", len(t.history), t.history);
}
