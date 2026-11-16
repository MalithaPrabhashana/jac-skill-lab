import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    "¡Hola, Ana! Mucho gusto. ¿De dónde eres?",
    "Estoy bien, gracias por preguntar. ¿Y tú, cómo estás hoy?",
    '{"fixed": "Estoy bien.", "mistakes": ["verb form"]}',
    '{"fixed": "Yo estoy bien.", "mistakes": ["verb form"]}',
    '{"fixed": "Ella es feliz.", "mistakes": []}',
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

    """Reply to the learner's message as their language tutor. Reply only in
    self.language, pitched at the learner's self.level (BEGINNER, INTERMEDIATE,
    or ADVANCED), and continue the ongoing conversation using the turns already
    in self.history."""
    def _reply(message: str) -> str by llm();

    def chat(message: str) -> str {
        reply = self._reply(message);
        self.history.append({"role": "user", "content": message});
        self.history.append({"role": "assistant", "content": reply});
        return reply;
    }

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
    tutor = Tutor(language="Spanish", level=Level.BEGINNER);
    print(tutor.chat("Hola, me llamo Ana."));
    print(tutor.chat("¿Cómo estás?"));

    correction = tutor.correct("Yo es bien.");
    print(correction.fixed, correction.mistakes);
    print("total mistakes:", tutor.mistakes_in(["Yo es bien.", "Ella es feliz."]));

    tutor.restart();
    print("history after restart:", tutor.history);
}
