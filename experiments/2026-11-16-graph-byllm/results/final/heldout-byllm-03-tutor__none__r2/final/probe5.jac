import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    "r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"
]);

obj Tutor {
    has history: list[dict[str, any]] = [];

    def chat_a(message: str) -> str by llm(memory=True);
    def chat_b(message: str) -> str by llm(chat_history=True);
    def chat_c(message: str) -> str by llm(stateful=True);
    def chat_d(message: str) -> str by llm(remember=True);
    def chat_e(message: str) -> str by llm(keep_history=True);
    def chat_f(message: str) -> str by llm(use_history=True);
    def chat_g(message: str) -> str by llm(with_history=True);
}

with entry {
    t = Tutor();
    t.chat_a("m"); print("a", len(t.history));
    t.chat_b("m"); print("b", len(t.history));
    t.chat_c("m"); print("c", len(t.history));
    t.chat_d("m"); print("d", len(t.history));
    t.chat_e("m"); print("e", len(t.history));
    t.chat_f("m"); print("f", len(t.history));
    t.chat_g("m"); print("g", len(t.history));
}
