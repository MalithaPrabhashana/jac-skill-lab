import from jaclang.byllm.lib { MockLLM }

enum Level {
    BEGINNER,
    INTERMEDIATE,
    ADVANCED
}

obj Correction {
    has fixed: str;
    has mistakes: list[str];
}

glob llm = MockLLM(
    outputs=[
        "¡Hola! Encantado de practicar español contigo. ¿De qué quieres hablar hoy?",
        "Se dice 'buenos días'. ¿Quieres practicar una frase con eso?",
        Correction(fixed="Yo tengo un gato.", mistakes=["'tiene' debe ser 'tengo' para la primera persona."]),
        Correction(fixed="Yo tengo un gato.", mistakes=["'tiene' debe ser 'tengo' para la primera persona."]),
        Correction(fixed="Ella come manzanas.", mistakes=[]),
    ]
);

obj Tutor {
    has language: str;
    has level: Level;
    has history: list[dict[str, any]] = [];

    """Reply as a friendly tutor conversing with the learner in the tutor's
    language, pitched at the learner's level."""
    def chat(message: str) -> str by llm(conversation=self.history);

    """Correct the learner's sentence."""
    def correct(sentence: str) -> Correction by llm();

    def mistakes_in(sentences: list[str]) -> int {
        total: int = 0;
        for s in sentences {
            total += len(self.correct(s).mistakes);
        }
        return total;
    }

    def restart() -> None {
        self.history = [];
    }
}

with entry {
    tutor = Tutor(language="Spanish", level=Level.BEGINNER);

    print(tutor.chat("Hola, quiero aprender español"));
    print(tutor.chat("Como se dice 'good morning'?"));
    print(f"history has {len(tutor.history)} messages");

    correction = tutor.correct("Yo tiene un gato.");
    print(f"fixed: {correction.fixed}");
    print(f"mistakes: {correction.mistakes}");

    total = tutor.mistakes_in(["Yo tiene un gato.", "Ella come manzanas."]);
    print(f"total mistakes across both sentences: {total}");

    tutor.restart();
    print(f"history has {len(tutor.history)} messages after restart");
}
