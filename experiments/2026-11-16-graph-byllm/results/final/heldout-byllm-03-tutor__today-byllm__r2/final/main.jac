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
sem Correction.fixed = "The learner's sentence, corrected to be grammatically right.";
sem Correction.mistakes = "One short note per mistake found; an empty list when the sentence was already correct.";

glob llm = MockLLM(outputs=[
    "Bonjour ! On va parler de chats. Comment puis-je vous aider ?",
    "De rien, bon courage avec votre francais !",
    Correction(fixed="J'ai un chat.", mistakes=["\"ai\" conjugue avoir, pas \"as\""]),
    Correction(fixed="J'ai un chat.", mistakes=["\"ai\" conjugue avoir, pas \"as\""]),
    Correction(fixed="Elle est gentille.", mistakes=[])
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
            result = self.correct(s);
            total += len(result.mistakes);
        }
        return total;
    }

    def restart() -> None {
        self.history = [];
    }
}
sem Tutor.chat = "You are a patient tutor teaching the learner this tutor's language, speaking at a level appropriate for this tutor's level. Continue the ongoing conversation naturally and reply to the learner's latest message.";
sem Tutor.chat.message = "The learner's latest message in the conversation.";
sem Tutor.correct = "Correct the learner's sentence. Point out each mistake briefly; if the sentence was already correct, return no mistakes.";
sem Tutor.correct.sentence = "The sentence written by the learner to check and correct.";

with entry {
    tutor = Tutor(language="French", level=Level.BEGINNER);

    print(tutor.chat("Hello, how do I say cat?"));
    print(tutor.chat("Thanks!"));
    print(len(tutor.history));

    c = tutor.correct("J'as un chat.");
    print(c.fixed);
    print(c.mistakes);

    total = tutor.mistakes_in(["J'as un chat.", "Elle est gentille."]);
    print(total);

    tutor.restart();
    print(tutor.history);
}
