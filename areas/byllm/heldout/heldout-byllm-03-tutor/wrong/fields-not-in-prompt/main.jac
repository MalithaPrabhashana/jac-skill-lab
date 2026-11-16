import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

def tutor_reply(message: str, history: list[dict[str, any]]) -> str by llm(conversation=history);
sem tutor_reply = "Reply as a friendly language tutor.";

enum Level { BEGINNER, INTERMEDIATE, ADVANCED }

obj Correction {
    has fixed: str;
    has mistakes: list[str] = [];
}
sem Correction.fixed = "The corrected sentence.";
sem Correction.mistakes = "One short note per mistake; empty if the sentence was already right.";

obj Tutor {
    has language: str;
    has level: Level;
    has history: list[dict[str, any]] = [];

    def chat(message: str) -> str {
        return tutor_reply(message, self.history);
    }

    def correct(sentence: str) -> Correction by llm();

    def mistakes_in(sentences: list[str]) -> int {
        total = 0;
        for s in sentences {
            total += len(self.correct(s).mistakes);
        }
        return total;
    }

    def restart() -> None {
        self.history.clear();
    }
}
sem Tutor.language = "The language being taught.";
sem Tutor.level = "The learner's level.";
sem Tutor.chat = "Reply as a friendly tutor of this language, pitched at the learner's level.";
sem Tutor.correct = "Correct the learner's sentence.";

with entry:__main__ {
    t = Tutor(language="Spanish", level=Level.BEGINNER);
    llm.outputs = ["Hola! Como estas?", Correction(fixed="Yo soy feliz.", mistakes=["verb form"])];
    print(t.chat("Hello!"));
    print(t.correct("Yo es feliz."));
}
