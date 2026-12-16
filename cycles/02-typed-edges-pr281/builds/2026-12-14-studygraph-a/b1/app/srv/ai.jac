"""The language-model calls StudyGraph makes: reading notes, extracting and linking concepts, quizzing, grading, tutoring."""

import from stdjac { ByEvent }

def transcribe(doc: File, title: str) -> str by llm(max_tokens=16000);

sem transcribe = "Transcribe a student's lecture notes into clean plain text. The file is a PDF, "
    "or a photo of handwritten notes, a whiteboard or slides. Keep every heading, definition, "
    "fact, formula, list item and example, in reading order, using simple Markdown headings and "
    "bullet lists. Write formulas in plain text. Do not add anything that is not in the file, do "
    "not summarise and do not comment. If the file holds no readable notes, return an empty "
    "string.";
sem transcribe.doc = "The uploaded notes.";
sem transcribe.title = "The name the student gave the notes.";

enum Level {
    EASY,
    MEDIUM,
    HARD,
}

sem Level.EASY = "A basic term or fact a beginner learns first.";
sem Level.MEDIUM = "An idea that needs some understanding of other concepts.";
sem Level.HARD = "A complex mechanism, derivation or idea that builds on several others.";

obj ConceptDraft {
    has name: str,
        definition: str,
        difficulty: Level;
}

sem ConceptDraft.name = "The concept's name, short and in Title Case, as the notes name it (2 to 6 "
    "words).";
sem ConceptDraft.definition = "One or two sentences that define the concept, using only what the "
    "notes say.";
sem ConceptDraft.difficulty = "How hard the concept is for a student meeting it in this course.";

def extract_concepts(title: str, text: str, reuse_names: list[str]) -> list[ConceptDraft] by llm(
    max_tokens=8000
);

sem extract_concepts = "List every key concept a student must learn from these lecture notes: "
    "terms, processes, structures, laws, theories, models and named methods that the notes "
    "explain. Every term the notes define or explain is a concept of its own (for example both "
    "genotype and phenotype, not one concept for the pair). Skip trivia and examples that are not "
    "concepts. Usually 5 to 25 concepts, more only for long notes. List a concept even when the "
    "course already has it: if it matches one of the reuse names (the same idea, a synonym, a "
    "plural or a different wording), write that reuse name exactly, so StudyGraph merges the two "
    "instead of making a copy. Never list two concepts that mean the same thing.";
sem extract_concepts.title = "The title of the notes.";
sem extract_concepts.text = "The text of the notes.";
sem extract_concepts.reuse_names = "Names of concepts the course already has, to reuse for "
    "matching concepts. Not a list to skip.";

enum Relation {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem Relation.PREREQUISITE_OF = "The source must be understood before the target can be. Example: "
    "'Diffusion' PREREQUISITE_OF 'Osmosis'.";
sem Relation.PART_OF = "The source is a component, stage, type or member of the target: the "
    "smaller thing points to the larger. Example: 'Nucleolus' PART_OF 'Nucleus', 'Calvin Cycle' "
    "PART_OF 'Photosynthesis'.";
sem Relation.RELATED_TO = "The two are closely connected in another way the notes show. Example: "
    "'Photosynthesis' RELATED_TO 'Chloroplasts'.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj LinkDraft {
    has source: str,
        target: str,
        relation: Relation,
        reason: str;
}

sem LinkDraft.source = "The exact name of the source concept, from the list given.";
sem LinkDraft.target = "The exact name of the target concept, from the list given.";
sem LinkDraft.relation = "How the source relates to the target.";
sem LinkDraft.reason = "A short sentence saying why, from the notes.";

def find_links(concepts: list[ConceptBrief], focus: list[str]) -> list[LinkDraft] by llm(
    max_tokens=8000
);

sem find_links = "Find how a course's concepts relate. Give the meaningful links that involve at "
    "least one of the focus concepts: what is a prerequisite of what, what is part of what, and "
    "what is related. Use only names from the concept list, exactly as written. Prefer "
    "PREREQUISITE_OF and PART_OF where they fit, and check their direction: the source is the "
    "prerequisite, or the part. Link the focus concepts to related concepts from the rest of the "
    "course too, not only to each other. Do not link every pair, only links a teacher would draw "
    "on a concept map. Give each pair of concepts at most one link.";
sem find_links.concepts = "Every concept of the course, with its definition.";
sem find_links.focus = "The concepts just added, whose links are wanted.";

def suggest_links(concepts: list[ConceptBrief], existing: list[str]) -> list[LinkDraft] by llm(
    max_tokens=6000
);

sem suggest_links = "Suggest up to 8 links that are missing from a student's concept map: "
    "connections between concepts that the existing links do not state, especially to concepts "
    "with few or no links. Use only names from the concept list, exactly as written. Check each "
    "link's direction: the source is the prerequisite, or the part. Do not repeat an existing link "
    "in either direction. Each reason says in one sentence why the link holds.";
sem suggest_links.concepts = "Every concept of the course, with its definition.";
sem suggest_links.existing = "The links the map has, each as 'source -> relation -> target'.";

obj QuizConcept {
    has name: str,
        definition: str,
        notes: str;
}

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

obj QuestionDraft {
    has concept: str,
        kind: QuestionKind,
        question: str,
        choices: list[str],
        correct_choice: int,
        ideal_answer: str;
}

sem QuestionDraft.concept = "The exact name of the concept the question tests, from the list given.";
sem QuestionDraft.question = "The question, answerable from the notes alone.";
sem QuestionDraft.choices = "For MULTIPLE_CHOICE, exactly 4 options, one correct and three "
    "plausible but wrong. Empty for SHORT_ANSWER.";
sem QuestionDraft.correct_choice = "For MULTIPLE_CHOICE, the 0-based index of the correct option. "
    "-1 for SHORT_ANSWER.";
sem QuestionDraft.ideal_answer = "A model answer in one to three sentences, taken from the notes. "
    "For MULTIPLE_CHOICE, why the correct option is right.";

def write_quiz(
    concepts: list[QuizConcept], multiple_choice: int, short_answer: int
) -> list[QuestionDraft] by llm(max_tokens=9000);

sem write_quiz = "Write a quiz for a student, one question per concept given, in the order given. "
    "Base every question and answer only on the concept's definition and the excerpt of the "
    "student's own notes; never use outside knowledge. Test understanding, not wording: ask why, "
    "how, what happens if, or to apply the idea. Write multiple_choice MULTIPLE_CHOICE questions "
    "and short_answer SHORT_ANSWER questions, mixed. Vary which option is correct.";
sem write_quiz.concepts = "The concepts to test, each with its definition and an excerpt of the "
    "notes about it.";
sem write_quiz.multiple_choice = "How many multiple-choice questions to write.";
sem write_quiz.short_answer = "How many short-answer questions to write.";

obj Grading {
    has score: float,
        correct_points: list[str],
        missing_points: list[str],
        explanation: str;
}

sem Grading.score = "From 0 to 1: how fully and correctly the answer covers the model answer. 1 is "
    "complete and correct, 0.5 partly right, 0 wrong or blank.";
sem Grading.correct_points = "What the student got right, each a short phrase. Empty if nothing.";
sem Grading.missing_points = "What was missing or wrong, each a short phrase. Empty if nothing.";
sem Grading.explanation = "Two or three friendly sentences to the student explaining the grade and "
    "the right idea, based on the notes.";

def grade_answer(question: str, ideal_answer: str, notes: str, answer: str) -> Grading by llm(
    max_tokens=1500
);

sem grade_answer = "Grade a student's short answer to a quiz question, using only the model answer "
    "and the excerpt of the student's notes as the truth. Accept other wordings, synonyms and "
    "small spelling mistakes; do not take marks for style. Be fair and encouraging.";
sem grade_answer.question = "The question asked.";
sem grade_answer.ideal_answer = "The model answer.";
sem grade_answer.notes = "The excerpt of the student's notes the question is based on.";
sem grade_answer.answer = "What the student wrote.";

obj Excerpt {
    has note: str,
        text: str;
}

obj Turn {
    has role: str,
        text: str;
}

def tutor_reply(
    question: str, excerpts: list[Excerpt], concepts: list[ConceptBrief], earlier: list[Turn]
) -> Iterator[ByEvent] by llm(max_tokens=1800);

sem tutor_reply = "You are StudyGraph's tutor, helping a student understand their own lecture "
    "notes. Answer the question using ONLY the excerpts of the student's notes and the concept "
    "list given; never use outside knowledge, even for well-known facts. After each statement, "
    "cite the note it came from by its exact title in square brackets, like [Lecture 2: The Cell]. "
    "If the excerpts and concepts do not contain the answer, say clearly that the notes do not "
    "cover it (start with: \"Your notes don't cover this\"), say what related topics the notes do "
    "cover if any, and do not guess. Explain simply and briefly, in short paragraphs or bullet "
    "points, and you may end with a quick check question. Use the earlier turns only to understand "
    "follow-up questions.";
sem tutor_reply.question = "The student's question.";
sem tutor_reply.excerpts = "The parts of the student's notes most related to the question, each "
    "with the title of its note.";
sem tutor_reply.concepts = "Concepts from the student's course with their definitions.";
sem tutor_reply.earlier = "The last few turns of the conversation, oldest first.";

obj ConceptLine {
    has name: str,
        mastery: float,
        reviews: int,
        last_score: float,
        due: bool;
}

obj StudyStats {
    has course: str,
        days_active_this_week: int,
        quizzes_this_week: int,
        average_score_this_week: float,
        streak_days: int,
        concepts: list[ConceptLine];
}

sem ConceptLine.mastery = "0 to 1: how well the student knows it. Below 0.4 weak, 0.75 and above "
    "strong.";
sem ConceptLine.reviews = "How many quiz questions on it the student has answered.";
sem ConceptLine.last_score = "0 to 1: the score of the last answer about it, -1 if never quizzed.";
sem ConceptLine.due = "Whether it is due for review now.";

obj StudySummary {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem StudySummary.overview = "Two or three encouraging sentences on how the student's week went, "
    "with the numbers that matter.";
sem StudySummary.strong = "Up to 5 concepts the student is strongest in, by name: only ones with "
    "mastery 0.4 or more, best first. Never one that was not quizzed. Empty if none qualify.";
sem StudySummary.weak = "Up to 5 quizzed concepts the student is weakest in, by name, weakest "
    "first.";
sem StudySummary.next_steps = "Three to five concrete things to study next, in order, naming the "
    "concepts.";

def weekly_summary(stats: StudyStats) -> StudySummary by llm(max_tokens=1500);

sem weekly_summary = "Write a student's weekly study summary for one course from their stats: "
    "strong areas, weak areas and what to study next. Only name concepts from the stats. If they "
    "have not been quizzed yet, say so and suggest starting with a quiz.";
