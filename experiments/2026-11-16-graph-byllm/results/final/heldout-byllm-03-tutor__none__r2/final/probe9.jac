import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=["r1", "r2"]);

obj Tutor {
    has history: list[dict[str, any]] = [];

    def _raw_chat(message: str) -> str by llm();

    def chat(message: str) -> str {
        reply = self._raw_chat(message);
        self.history.append({"role": "user", "content": message});
        self.history.append({"role": "assistant", "content": reply});
        return reply;
    }
}

with entry {
    t = Tutor();
    print(t.chat("hi"));
    print("after1", len(t.history));
    print(t.chat("bye"));
    print("after2", len(t.history));
}
