import from jaclang.byllm.lib { MockLLM }

enum Level { BEGINNER, INTERMEDIATE, ADVANCED }

obj Correction {
    has fixed: str;
    has mistakes: list[str];
}
sem Correction.fixed = "The corrected version of the learner's sentence.";
sem Correction.mistakes = "One short note per mistake found in the sentence; an empty list when the sentence was already correct.";

glob llm = MockLLM(outputs=[
    "Bonjour ! Comment puis-je vous aider aujourd'hui ?",
    "Je vais bien, merci ! Et vous ?",
    Correction(fixed="I am fine.", mistakes=["subject-verb agreement: 'I are' should be 'I am'"]),
    Correction(fixed="She went home.", mistakes=["verb tense: 'go' should be 'went'"]),
    Correction(fixed="He plays football.", mistakes=["verb agreement: 'play' should be 'plays'"])
]);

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
sem Tutor.chat = "Hold a running conversation with the learner, in self.language, pitched at the difficulty of self.level. Reply naturally as a friendly language tutor, continuing the conversation so far.";
sem Tutor.chat.message = "The learner's latest message in the conversation.";
sem Tutor.correct = "Correct the learner's sentence.";
sem Tutor.correct.sentence = "The learner's sentence, written in self.language, to check and correct.";

with entry {
    tutor = Tutor(language="French", level=Level.BEGINNER);

    print(tutor.chat("Hello!"));
    print(tutor.chat("How are you?"));

    c = tutor.correct("I are fine.");
    print(c.fixed, c.mistakes);

    total = tutor.mistakes_in(["She go home.", "He play football."]);
    print(total);

    tutor.restart();
    print(tutor.history);
}
