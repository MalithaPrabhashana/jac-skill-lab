import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

enum Level { BEGINNER, INTERMEDIATE, ADVANCED }

obj Correction {
    has fixed: str;
    has mistakes: list[str];
}
sem Correction.fixed = "The corrected version of the learner's sentence.";
sem Correction.mistakes = "One short note per mistake; an empty list when the sentence was already correct.";

obj Tutor {
    has language: str;
    has level: Level;
    has history: list[dict[str, any]] = [];

    def chat(message: str) -> str by llm(
        conversation=self.history,
        system_prompt=f"You are a friendly tutor teaching the learner {self.language}. The learner's level is {self.level}. Reply in {self.language}, keeping the conversation natural and suited to their level."
    );

    def correct(sentence: str) -> Correction by llm();

    def mistakes_in(sentences: list[str]) -> int {
        total = 0;
        for s in sentences {
            c = self.correct(s);
            total += len(c.mistakes);
        }
        return total;
    }

    def restart() -> None {
        self.history = [];
    }
}
sem Tutor.correct = "Correct the learner's sentence.";
sem Tutor.correct.sentence = "The learner's sentence, written in the tutor's target language, to check for mistakes.";

with entry:__main__ {
    llm.outputs = [
        "¡Hola! ¿Cómo estás hoy?",
        "Muy bien, gracias. ¿Y tú?",
        Correction(fixed="Yo tengo un gato.", mistakes=["Use 'tengo' instead of 'tiene' for first person."]),
        Correction(fixed="Ella come manzanas.", mistakes=[]),
        Correction(fixed="Nosotros vamos al cine.", mistakes=["Verb conjugation: 'vamos' not 'va'."]),
        "¡Hola de nuevo! Empecemos otra vez.",
    ];

    tutor = Tutor(language="Spanish", level=Level.BEGINNER);
    print(tutor.chat("Hola"));
    print(tutor.chat("Estoy bien"));
    print(tutor.correct("Yo tiene un gato."));
    print(tutor.mistakes_in(["Ella come manzanas.", "Nosotros va al cine."]));
    tutor.restart();
    print(tutor.history);
    print(tutor.chat("Hola otra vez"));
}
