"""What the language model does: reads notes, finds concepts and links, writes and grades quizzes, tutors, summarises.

Every function here is answered by the project's `llm` plugin (OpenAI, set in jac.toml). Callers catch `ByError`.
"""

import from stdjac { ByEvent }

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic fact or term a beginner grasps quickly.";
sem Difficulty.MEDIUM = "Needs some understanding of other ideas or a few steps of reasoning.";
sem Difficulty.HARD = "Abstract, multi-step or builds on several other concepts.";

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty;
}

sem FoundConcept.name = "The concept's short canonical name, in Title Case, 1 to 5 words. Reuse a "
    "known name exactly when it is the same idea.";
sem FoundConcept.definition = "One or two sentences defining it, using only what the notes say.";
sem FoundConcept.difficulty = "How hard the concept is for a student.";

obj ConceptList {
    has concepts: list[FoundConcept];
}

sem ConceptList.concepts = "The key concepts the notes teach, most important first, at most 25.";

enum LinkKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem LinkKind.PREREQUISITE_OF = "The source must be understood before the target.";
sem LinkKind.PART_OF = "The source is a component, case or sub-topic of the target.";
sem LinkKind.RELATED_TO = "The two are closely connected in another way.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj FoundLink {
    has source: str,
        target: str,
        kind: LinkKind;
}

sem FoundLink.source = "A concept name copied exactly from the list.";
sem FoundLink.target = "Another concept name copied exactly from the list.";

obj LinkList {
    has links: list[FoundLink];
}

sem LinkList.links = "The relationships, each between two different concepts of the list.";

obj Suggestion {
    has source: str,
        target: str,
        kind: LinkKind,
        reason: str;
}

sem Suggestion.source = "A concept name copied exactly from the list.";
sem Suggestion.target = "Another concept name copied exactly from the list.";
sem Suggestion.reason = "One short sentence saying why the link holds.";

obj SuggestionList {
    has suggestions: list[Suggestion];
}

sem SuggestionList.suggestions = "Up to 8 links that are missing, the most useful first.";

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

obj QuizSource {
    has concept: str,
        definition: str,
        excerpt: str;
}

obj WrittenQuestion {
    has concept: str,
        kind: QuestionKind,
        prompt: str,
        choices: list[str],
        answer_index: int,
        model_answer: str,
        explanation: str;
}

sem WrittenQuestion.concept = "The concept name the question tests, copied exactly from the "
    "sources.";
sem WrittenQuestion.prompt = "The question, answerable from the notes alone.";
sem WrittenQuestion.choices = "For MULTIPLE_CHOICE exactly 4 plausible options with one correct; "
    "empty for SHORT_ANSWER.";
sem WrittenQuestion.answer_index = "For MULTIPLE_CHOICE the 0-based index of the correct choice; "
    "-1 for SHORT_ANSWER.";
sem WrittenQuestion.model_answer = "A complete correct answer, as the notes would give it.";
sem WrittenQuestion.explanation = "One or two sentences explaining why the answer is right, citing "
    "the notes.";

obj WrittenQuiz {
    has questions: list[WrittenQuestion];
}

sem WrittenQuiz.questions = "One question per source concept, in the order given.";

obj Grade {
    has score: float,
        right: str,
        missing: str,
        feedback: str;
}

sem Grade.score = "From 0.0 (wrong or blank) to 1.0 (complete and correct). Partial credit is "
    "allowed.";
sem Grade.right = "What they got right, said to the student as 'you', briefly; empty if nothing.";
sem Grade.missing = "What is missing or wrong, said to the student as 'you', briefly; empty if "
    "nothing.";
sem Grade.feedback = "One or two encouraging sentences to the student, as 'you', explaining the "
    "grade.";

obj Turn {
    has role: str,
        text: str;
}

obj ConceptStat {
    has name: str,
        mastery: float,
        reviews: int,
        difficulty: str;
}

obj WeeklyReport {
    has headline: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem WeeklyReport.headline = "One or two encouraging sentences summing up the week.";
sem WeeklyReport.strong = "Up to 5 strong areas, each a short phrase naming concepts.";
sem WeeklyReport.weak = "Up to 5 weak areas, each a short phrase naming concepts.";
sem WeeklyReport.next_steps = "Up to 5 concrete things to study next, in order.";

def read_document(document: File, title: str) -> str by llm(max_tokens=16000);

sem read_document = "Transcribe the lecture notes in the document (a PDF, a photo of handwritten "
    "notes or a whiteboard) into plain text. Keep headings, lists, formulas and the order of the "
    "content. Write only what is in the document; mark anything unreadable as [unreadable].";
sem read_document.title = "The name the student gave the notes.";

def find_concepts(title: str, text: str, known: list[str]) -> ConceptList by llm(max_tokens=8000);

sem find_concepts = "Find the key concepts a student must learn from these lecture notes. Use only "
    "the notes. Skip trivia, names of people and examples that are not ideas themselves.";
sem find_concepts.text = "The text of the notes.";
sem find_concepts.known = "Concept names already saved for this course. When a concept is the same "
    "idea as a known one, use the known name exactly.";

def find_links(concepts: list[ConceptBrief], focus: list[str]) -> LinkList by llm(max_tokens=6000);

sem find_links = "Find how the concepts of one course relate. Only state links a student would "
    "agree with from the definitions. Each pair at most once.";
sem find_links.focus = "Concepts just added: every link should involve at least one of them.";

def suggest_links(concepts: list[ConceptBrief], existing: list[str]) -> SuggestionList by llm(
    max_tokens=4000
);

sem suggest_links = "Suggest links between the course's concepts that are missing from the concept "
    "map. Never repeat an existing link.";
sem suggest_links.existing = "Links already in the map, as 'source -> kind -> target'.";

def write_quiz(
    sources: list[QuizSource], multiple_choice: int, short_answer: int
) -> WrittenQuiz by llm(max_tokens=10000);

sem write_quiz = "Write a quiz testing a student on their own lecture notes. Base every question "
    "only on the given definitions and excerpts. Vary the question styles; avoid yes/no questions.";
sem write_quiz.sources = "The concepts to test, with excerpts from the student's notes.";
sem write_quiz.multiple_choice = "How many questions should be MULTIPLE_CHOICE.";
sem write_quiz.short_answer = "How many questions should be SHORT_ANSWER.";

def grade_answer(
    question: str, model_answer: str, excerpt: str, student_answer: str
) -> Grade by llm(max_tokens=1500);

sem grade_answer = "Grade a student's short answer fairly against the notes. Accept different "
    "wording with the same meaning. Judge only by the notes.";
sem grade_answer.excerpt = "What the student's notes say on the topic.";

def tutor(question: str, notes: str, concepts: str, recent: list[Turn]) -> Iterator[ByEvent] by llm(
    max_tokens=3000,
    system_prompt="You are StudyGraph's tutor. Answer ONLY from the student's notes given in "
        "`notes` and `concepts`. Each excerpt starts with its note title in double square "
        "brackets, like [[Cell Biology]]. After each claim, cite the note it came from with that "
        "exact marker, e.g. [[Cell Biology]]. If the notes do not cover the question, say plainly "
        "that your notes do not cover it and suggest what to add; never answer from general "
        "knowledge, and do not cite a note for a statement that the notes do not cover it. Be "
        "clear and concise, use short paragraphs or bullet lists, and Markdown bold for key terms.",
);

sem tutor = "Answer the student's question from their notes.";
sem tutor.notes = "Excerpts from the student's notes that may be relevant.";
sem tutor.concepts = "The course's concepts and their definitions.";
sem tutor.recent = "The latest turns of this conversation, oldest first.";

def write_report(
    course: str, stats: list[ConceptStat], quizzes: int, average: float
) -> WeeklyReport by llm(max_tokens=2000);

sem write_report = "Write a student's weekly study summary for one course from their mastery data. "
    "Mastery runs 0 to 1: under 0.4 is weak, 0.75 and over is strong. Concepts never reviewed have "
    "0 reviews.";
sem write_report.quizzes = "Quizzes finished in the last 7 days.";
sem write_report.average = "Average quiz score in the last 7 days, 0 to 1.";
