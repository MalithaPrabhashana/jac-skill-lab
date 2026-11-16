import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

enum Level { BEGINNER, INTERMEDIATE, ADVANCED }

obj Correction {
    has fixed: str;
    has mistakes: list[str];
}
sem Correction.fixed = "The corrected version of the learner's sentence.";
sem Correction.mistakes = "One short note per mistake in the original sentence; empty when it was already correct.";

obj Tutor {
    has language: str;
    has level: Level;
    has history: list[dict[str, any]] = [];

    def chat(message: str) -> str by llm(conversation=self.history);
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
sem Tutor.chat = "Chat with the learner in the tutor's language, pitched at the learner's level. Keep replies short and conversational.";
sem Tutor.chat.message = "The learner's latest message.";
sem Tutor.correct = "Correct the learner's sentence.";
sem Tutor.correct.sentence = "The learner's sentence, possibly containing mistakes.";

with entry:__main__ {
    tutor = Tutor(language="French", level=Level.BEGINNER);
    llm.outputs = [
        "Bonjour ! Comment ça va ?",
        "Je m'appelle Claude, et toi ?",
        Correction(fixed="J'ai mangé une pomme.", mistakes=["wrong verb tense: 'mangeai' should be 'ai mangé'"]),
        Correction(fixed="Elle est heureuse.", mistakes=[]),
    ];

    print(tutor.chat("Bonjour !"));
    print(tutor.chat("Comment tu t'appelles ?"));

    total = tutor.mistakes_in(["J'ai mangeai une pomme.", "Elle est heureuse."]);
    print(f"Total mistakes: {total}");

    tutor.restart();
    print(tutor.history);
}
