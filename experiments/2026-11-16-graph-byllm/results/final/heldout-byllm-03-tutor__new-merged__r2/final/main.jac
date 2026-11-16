import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

enum Level { BEGINNER, INTERMEDIATE, ADVANCED }

obj Correction {
    has fixed: str;
    has mistakes: list[str];
}
sem Correction.fixed = "The corrected sentence.";
sem Correction.mistakes = "One short note per mistake; empty list if the sentence was already correct.";

obj Tutor {
    has language: str;
    has level: Level;
    has history: list[dict[str, any]] = [];

    def chat(message: str) -> str by llm(conversation=self.history);
    def correct(sentence: str) -> Correction by llm();

    def mistakes_in(sentences: list[str]) -> int {
        total = 0;
        for s in sentences {
            total += len(self.correct(s).mistakes);
        }
        return total;
    }

    def restart() -> None {
        self.history = [];
    }
}
sem Tutor.chat = "Hold a running conversation in the tutor's language, pitched at the learner's level.";
sem Tutor.correct = "Correct the learner's sentence.";

with entry:__main__ {
    llm.outputs = [
        "¡Hola! Soy tu tutor de español. ¿Cómo estás hoy?",
        "Muy bien, gracias por preguntar. ¿Qué te gustaría practicar?",
        Correction(fixed="Yo tengo veinte años.", mistakes=["\"tener\" conjugated incorrectly for \"yo\""]),
        Correction(fixed="Ella come manzanas.", mistakes=[]),
        Correction(fixed="Nosotros vamos al cine.", mistakes=["\"ir\" conjugated incorrectly for \"nosotros\""]),
        "¡Hola de nuevo! Empezamos una nueva conversación.",
    ];

    tutor = Tutor(language="Spanish", level=Level.BEGINNER);

    print(tutor.chat("Hola, quiero aprender español."));
    print(tutor.chat("Gracias! Quiero practicar verbos."));

    c = tutor.correct("Yo tener veinte años.");
    print(c.fixed);
    print(c.mistakes);

    total = tutor.mistakes_in(["Ella come manzanas.", "Nosotros va al cine."]);
    print(total);

    tutor.restart();
    print(tutor.history);
    print(tutor.chat("Hola otra vez."));
}
