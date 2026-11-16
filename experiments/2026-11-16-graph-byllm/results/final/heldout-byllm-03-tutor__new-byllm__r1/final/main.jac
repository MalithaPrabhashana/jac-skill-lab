import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

enum Level { BEGINNER, INTERMEDIATE, ADVANCED }

obj Correction {
    has fixed: str;
    has mistakes: list[str];
}

obj Tutor {
    has language: str;
    has level: Level;
    has history: list[dict[str, any]] = [];

    def chat(message: str) -> str by llm(
        conversation=self.history,
        system_prompt=f"You are a {self.language} tutor. The learner's level is {self.level}."
    );
    def correct(sentence: str) -> Correction by llm();

    def mistakes_in(sentences: list[str]) -> int {
        total = 0;
        for s in sentences {
            correction = self.correct(s);
            total += len(correction.mistakes);
        }
        return total;
    }

    def restart() -> None {
        self.history = [];
    }
}

sem Tutor.chat = "Chat with the learner in the tutor's language, at the learner's level.";
sem Tutor.correct = "Correct the learner's sentence.";
sem Tutor.correct.sentence = "The learner's sentence to correct.";

with entry:__main__ {
    llm.outputs = [
        "¡Hola! ¿Cómo estás hoy?",
        "Me alegra escuchar eso. ¿Qué planes tienes para hoy?",
        Correction(fixed="Yo tengo un gato.", mistakes=["\"tener\" should be conjugated as \"tengo\" for \"yo\""]),
        Correction(fixed="Ella come manzanas.", mistakes=["missing plural \"s\" on \"manzana\""]),
        Correction(fixed="Nosotros vamos a la playa.", mistakes=[]),
        "¡Hola de nuevo! Empecemos otra vez."
    ];

    tutor = Tutor(language="Spanish", level=Level.BEGINNER);

    print(tutor.chat("Hola, ¿cómo estás?"));
    print(tutor.chat("Estoy bien, gracias."));

    correction = tutor.correct("Yo tener un gato.");
    print(f"Fixed: {correction.fixed}");
    print(f"Mistakes: {correction.mistakes}");

    total = tutor.mistakes_in(["Ella come manzana.", "Nosotros vamos a la playa."]);
    print(f"Total mistakes: {total}");

    tutor.restart();
    print(tutor.chat("Hola de nuevo"));
}
