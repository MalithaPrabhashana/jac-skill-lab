import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

enum Level { BEGINNER, INTERMEDIATE, ADVANCED }

obj Correction {
    has fixed: str;
    has mistakes: list[str];
}
sem Correction.fixed = "The learner's sentence, corrected.";
sem Correction.mistakes = "One short note per mistake found; empty if the sentence was already correct.";

obj Tutor {
    has language: str;
    has level: Level;
    has history: list[dict[str, any]] = [];

    def chat(message: str) -> str by llm(conversation=self.history);
    def correct(sentence: str) -> Correction by llm();

    def mistakes_in(sentences: list[str]) -> int {
        total: int = 0;
        for s in sentences {
            result: Correction = self.correct(s);
            total += len(result.mistakes);
        }
        return total;
    }

    def restart() -> None {
        self.history = [];
    }
}
sem Tutor.chat = "Chat with the learner in Tutor.language, at a level appropriate for Tutor.level. Reply as a friendly language tutor, continuing the ongoing conversation.";
sem Tutor.correct = "Correct the learner's sentence.";

with entry:__main__ {
    llm.outputs = [
        "¡Buenos días! Eso significa 'good morning' en español.",
        "¡Buenas noches! Significa 'good night'.",
        Correction(fixed="Yo tengo un gato.", mistakes=["'tiene' should be 'tengo' for the subject 'yo'"]),
        Correction(fixed="Yo tengo un gato.", mistakes=["'tiene' should be 'tengo' for the subject 'yo'"]),
        Correction(fixed="Ella es feliz.", mistakes=[]),
    ];

    tutor = Tutor(language="Spanish", level=Level.INTERMEDIATE);

    print(tutor.chat("Hola, how do you say 'good morning'?"));
    print(tutor.chat("Thanks! And good night?"));

    fix = tutor.correct("Yo tiene un gato.");
    print(f"Fixed: {fix.fixed}, mistakes: {fix.mistakes}");

    total = tutor.mistakes_in(["Yo tiene un gato.", "Ella es feliz."]);
    print(f"Total mistakes: {total}");

    tutor.restart();
    print(f"History after restart: {tutor.history}");
}
