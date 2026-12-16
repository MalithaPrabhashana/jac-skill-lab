obj ConceptState {
    has name: str,
        mastery: int,
        level: str,
        due: bool;
}

obj WeekAnswer {
    has concept: str,
        score: float,
        missing: str;
}

obj WeeklySummary {
    has strong: str,
        weak: str,
        plan: list[str];
}

sem ConceptState.mastery = "How well it is known, from 0 to 100.";
sem ConceptState.level = "weak, learning, strong, or untested when no quiz has asked about it yet.";
sem ConceptState.due = "True when it is time to review it.";
sem WeekAnswer.missing = "What was missing or wrong in the student's answer.";
sem WeeklySummary.strong = "What the student knows well or improved on, in one to three sentences. "
    "When nothing is strong yet, say so kindly and name what is closest.";
sem WeeklySummary.weak = "What is weak and the misunderstanding behind it, taken from what their "
    "answers were missing, in one to three sentences.";
sem WeeklySummary.plan = "Two to four things to do next, most useful first, each one short "
    "sentence that starts with a verb and names the concepts.";

def write_week(
    concepts: list[ConceptState], quizzes: int, answers: list[WeekAnswer]
) -> WeeklySummary by llm(max_tokens=4000);

sem write_week = "Write a student's weekly study summary for one course, speaking to them as you. "
    "Use only these facts. Be specific and encouraging, in plain words without markdown. Write "
    "concept names as they are given. Don't call an untested concept weak: it is only new.";
sem write_week.concepts = "Every concept of the course, weakest first.";
sem write_week.quizzes = "How many quizzes they finished in the last 7 days.";
sem write_week.answers = "Their quiz answers of the last 7 days.";
