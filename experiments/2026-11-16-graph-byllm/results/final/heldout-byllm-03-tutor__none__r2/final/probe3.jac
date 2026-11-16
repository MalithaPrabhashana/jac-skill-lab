import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    "Hi there! How can I help you learn today?",
    "Great question, let's keep practicing!",
    '{"fixed": "I am fine.", "mistakes": ["subject-verb agreement"]}',
    '{"fixed": "She is happy.", "mistakes": []}',
]);

enum Level {
    BEGINNER,
    INTERMEDIATE,
    ADVANCED
}

obj Correction {
    has fixed: str;
    has mistakes: list[str];
}

obj Tutor {
    has language: str;
    has level: Level;
    has history: list[dict[str, any]] = [];

    """Chat with the learner as their language tutor."""
    def chat(message: str) -> str by llm();

    """Correct the learner's sentence."""
    def correct(sentence: str) -> Correction by llm();

    def mistakes_in(sentences: list[str]) -> int {
        total: int = 0;
        for s in sentences {
            result = self.correct(s);
            total += len(result.mistakes);
        }
        return total;
    }

    def restart() -> None {
        self.history = [];
    }
}

with entry {
    t = Tutor(language="Spanish", level=Level.BEGINNER);
    print(t.chat("Hola"));
    print("history after 1 chat:", len(t.history));
    print(t.chat("Gracias"));
    print("history after 2 chats:", len(t.history));
    n = t.mistakes_in(["I is fine.", "She is happy."]);
    print("mistakes total:", n);
    print("history after correct calls (should be unchanged):", len(t.history));
    t.restart();
    print("history after restart:", len(t.history));
}
