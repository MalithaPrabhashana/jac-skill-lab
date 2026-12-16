"""What StudyGraph asks the language model: reading notes, concepts and links, quizzes, and the tutor's answers."""

import from stdjac { ByEvent }

obj NoteText {
    has title: str,
        text: str;
}

sem NoteText = "The notes of one document, read into plain text.";
sem NoteText.title = "A short title for the notes, from their heading or main topic: at most 8 "
    "words.";
sem NoteText.text = "Everything the document says, transcribed faithfully as plain text, keeping "
    "its headings, lists and formulas on lines of their own. A diagram or a drawing is described "
    "briefly in [square brackets]. Nothing is added that the document does not say.";

def read_document(document: File) -> NoteText by llm(max_tokens=16000, max_output_retries=2);

sem read_document = "Read a student's lecture notes, a PDF or a photo of handwritten notes or a "
    "whiteboard, and transcribe them into text. If part of it is illegible, write [illegible] "
    "there rather than guessing.";
sem read_document.document = "The uploaded notes.";

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic fact or term a student can learn from one reading.";
sem Difficulty.MEDIUM = "An idea that needs some understanding of other concepts.";
sem Difficulty.HARD = "An abstract, multi-step or easily confused idea.";

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        same_as: str;
}

sem FoundConcept.name = "The concept's usual name, short (1 to 5 words), in singular form and "
    "title case unless it is a symbol or formula.";
sem FoundConcept.definition = "One or two sentences defining the concept using only what the notes "
    "say.";
sem FoundConcept.difficulty = "How hard the concept is for a student meeting it in these notes.";
sem FoundConcept.same_as = "If this concept is the same idea as one of the known concepts (the "
    "same thing under another wording, a synonym, an abbreviation or a plural), that known "
    "concept's name exactly as listed. Otherwise an empty string.";

obj FoundConcepts {
    has concepts: list[FoundConcept];
}

sem FoundConcepts.concepts = "The key concepts of the notes, most important first: between 3 and "
    "25 of them, each a distinct idea a student should learn. No duplicates.";

def extract_concepts(title: str, notes: str, known: list[str]) -> FoundConcepts by llm(
    max_tokens=8000, max_output_retries=2
);

sem extract_concepts = "Pull the key concepts out of a student's lecture notes so they can be "
    "studied and quizzed. Use only what the notes say: never add outside facts to a definition. "
    "Prefer the terms the notes themselves use.";
sem extract_concepts.title = "The title of the notes.";
sem extract_concepts.notes = "The text of the notes.";
sem extract_concepts.known = "Concepts the course already has from other notes. Reuse one through "
    "same_as when the notes talk about the same idea.";

enum LinkKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem LinkKind.PREREQUISITE_OF = "The source must be understood before the target can be: the source "
    "is the more basic idea. Example: Diffusion PREREQUISITE_OF Osmosis.";
sem LinkKind.PART_OF = "The source is a component, stage, step or kind of the target: the source "
    "is the part, the target the whole. Example: Nucleus PART_OF Eukaryotic Cell, Calvin Cycle "
    "PART_OF Photosynthesis. Never the whole PART_OF its part.";
sem LinkKind.RELATED_TO = "The two are closely connected in another way the notes state, such as "
    "one producing, using or contrasting with the other.";

obj FoundLink {
    has statement: str,
        source: str,
        target: str,
        kind: LinkKind,
        reason: str;
}

sem FoundLink.statement = "First, the relation as a true sentence about the subject, in one of "
    "three forms: '<A> must be learned before <B>', '<A> is a part, stage or kind of <B>', or '<A> "
    "is related to <B> because ...'. A is then the source and B the target.";
sem FoundLink.source = "The name of the concept the link starts from, exactly as listed.";
sem FoundLink.target = "The name of the concept the link goes to, exactly as listed. Never the "
    "same as the source.";
sem FoundLink.kind = "How the source relates to the target. Read it as a sentence, source KIND "
    "target, and check it is true in that direction; swap source and target if it reads backwards.";
sem FoundLink.reason = "A short phrase saying why, from the notes.";

obj FoundLinks {
    has links: list[FoundLink];
}

obj ConceptBrief {
    has name: str,
        definition: str;
}

def link_concepts(notes: str, concepts: list[ConceptBrief], others: list[str]) -> FoundLinks by llm(
    max_tokens=6000, max_output_retries=2
);

sem link_concepts = "Find how the concepts of one set of lecture notes relate to each other and to "
    "the course's other concepts. Give only links the notes support, at most 40, each pair once. "
    "Every link involves at least one of the listed concepts. Prefer fewer, accurate links over "
    "many weak ones: each link must be one a teacher of the subject would agree with.";
sem link_concepts.notes = "The text of the notes the concepts came from.";
sem link_concepts.concepts = "The concepts found in these notes.";
sem link_concepts.others = "Names of the course's other concepts, which a link may also reach.";

def suggest_links(concepts: list[ConceptBrief], existing: list[str]) -> FoundLinks by llm(
    max_tokens=4000, max_output_retries=2
);

sem suggest_links = "Suggest links that are missing from a student's concept map: pairs of "
    "concepts that clearly relate (a prerequisite, a part, or a close relation) but are not linked "
    "yet. Give the most useful ones first, at most 12, and none that already exist in either "
    "direction. If none are clearly missing, give an empty list.";
sem suggest_links.concepts = "Every concept in the course, with its definition.";
sem suggest_links.existing = "The links that exist already, written 'source -> target (kind)'.";

obj QuizSource {
    has concept: str,
        definition: str,
        difficulty: str,
        excerpts: str;
}

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

sem QuestionKind.MULTIPLE_CHOICE = "Four options, exactly one of them correct.";
sem QuestionKind.SHORT_ANSWER = "The student writes an answer of one to three sentences.";

obj WrittenQuestion {
    has concept: str,
        kind: QuestionKind,
        question: str,
        options: list[str],
        correct_option: int,
        model_answer: str,
        explanation: str;
}

sem WrittenQuestion.concept = "The concept the question tests, exactly as named in the sources.";
sem WrittenQuestion.question = "The question, answerable from the excerpts alone. It must not give "
    "its own answer away.";
sem WrittenQuestion.options = "For MULTIPLE_CHOICE: exactly four short, plausible, distinct "
    "options. For SHORT_ANSWER: an empty list.";
sem WrittenQuestion.correct_option = "For MULTIPLE_CHOICE: the index (0 to 3) of the correct "
    "option. For SHORT_ANSWER: -1.";
sem WrittenQuestion.model_answer = "The correct answer as the notes give it, in one or two "
    "sentences.";
sem WrittenQuestion.explanation = "Why the answer is right, in one or two sentences grounded in "
    "the notes.";

obj WrittenQuiz {
    has questions: list[WrittenQuestion];
}

sem WrittenQuiz.questions = "Exactly one question per source concept, in the order the concepts "
    "are given.";

def write_quiz(sources: list[QuizSource], short_answers: int) -> WrittenQuiz by llm(
    max_tokens=8000, max_output_retries=2
);

sem write_quiz = "Write a study quiz for a student from their own lecture notes. Use only facts "
    "found in each concept's definition and excerpts: never test anything the notes do not say. "
    "Questions check understanding rather than wording, and suit the concept's difficulty.";
sem write_quiz.sources = "The concepts to test, each with its definition and excerpts from the "
    "student's notes.";
sem write_quiz.short_answers = "How many of the questions are SHORT_ANSWER; the rest are "
    "MULTIPLE_CHOICE. Spread the short answers through the quiz.";

obj Grade {
    has score: float,
        right: str,
        missing: str,
        feedback: str;
}

sem Grade.score = "From 0 to 1: 1 for a complete and correct answer, 0 for a wrong or empty one, "
    "and partial credit for a partly correct one, such as 0.5 for half the key idea.";
sem Grade.right = "What the student got right, in one short sentence, or an empty string if "
    "nothing.";
sem Grade.missing = "What was missing or wrong, in one short sentence, or an empty string if "
    "nothing.";
sem Grade.feedback = "Friendly feedback to the student in one or two sentences, explaining the "
    "correct idea using the notes.";

def grade_answer(question: str, model_answer: str, excerpts: str, answer: str) -> Grade by llm(
    max_tokens=1500, max_output_retries=2
);

sem grade_answer = "Grade a student's short answer to a quiz question against the model answer and "
    "their own notes. Judge the meaning, not the wording or spelling. An answer that is blank, off "
    "topic or says it does not know scores 0.";
sem grade_answer.question = "The question asked.";
sem grade_answer.model_answer = "The expected answer.";
sem grade_answer.excerpts = "What the student's notes say about it.";
sem grade_answer.answer = "The student's answer.";

obj Passage {
    has ref: int,
        note: str,
        text: str;
}

sem Passage.ref = "The number of the note this passage comes from, used to cite it as [ref].";
sem Passage.note = "The title of the note.";

obj PastTurn {
    has role: str,
        text: str;
}

def tutor_reply(
    question: str, passages: list[Passage], concepts: list[ConceptBrief], recent: list[PastTurn]
) -> Iterator[ByEvent] by llm(
    max_tokens=1500,
    system_prompt="You are StudyGraph's tutor. You answer a student's questions using ONLY the "
        "passages from their own lecture notes and the concept definitions you are given. Never "
        "use outside knowledge, even if you know the answer. After each sentence or bullet that "
        "uses a passage, cite it with its number in square brackets, like [1] or [2]. If the "
        "passages do not contain the answer, say plainly, speaking to the student, that 'Your "
        "notes don't cover this' and suggest what to upload or ask instead; do not guess. Write in "
        "plain text: short paragraphs, '- ' for bullet points, **bold** for key terms. Keep "
        "answers concise and friendly.",
);

sem tutor_reply = "Answer the student's question from their notes, citing the passages used.";
sem tutor_reply.question = "The student's question.";
sem tutor_reply.passages = "Passages from the student's notes that may be relevant, each with the "
    "number to cite it by.";
sem tutor_reply.concepts = "Concepts from the student's course that may be relevant, with "
    "definitions taken from the same notes.";
sem tutor_reply.recent = "The last few turns of the conversation, oldest first, for follow-up "
    "questions. Never a source of facts.";

obj ConceptStanding {
    has name: str,
        difficulty: str,
        mastery: float,
        band: str,
        reviews: int,
        week_scores: list[float] = [];
}

sem ConceptStanding = "Where the student stands on one concept of the course.";
sem ConceptStanding.mastery = "Mastery from 0 (not known) to 1 (fully known), from quiz results; 0 "
    "with 0 reviews means not quizzed yet.";
sem ConceptStanding.band = "The app's label for the mastery: 'strong' (75% or more), 'learning' "
    "(40-74%), 'weak' (under 40%) or 'not quizzed'. Call a concept strong only if its band is "
    "strong, or if it is learning and every score this week was high; say 'getting there' "
    "otherwise.";
sem ConceptStanding.reviews = "How many quiz questions on it the student has answered in total.";
sem ConceptStanding.week_scores = "Scores from 0 to 1 of the student's answers on it in the last 7 "
    "days.";

obj WeekActivity {
    has days_studied: int,
        quizzes: int,
        questions: int,
        average_score: float,
        notes_added: list[str] = [],
        tutor_questions: int = 0;
}

sem WeekActivity = "What the student did in this course in the last 7 days.";
sem WeekActivity.average_score = "The average quiz answer score from 0 to 1, or 0 if none.";

obj StudySummary {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem StudySummary = "A short, encouraging weekly study summary written to the student.";
sem StudySummary.overview = "Two or three sentences to the student ('you') on how this week went, "
    "with real numbers from the activity.";
sem StudySummary.strong = "Up to 4 concept names, or areas made of them, the student is strong in, "
    "each with a few words on why. Empty if none is strong yet.";
sem StudySummary.weak = "Up to 4 concept names, or areas made of them, the student is weak in or "
    "has not practised, each with a few words on why.";
sem StudySummary.next_steps = "Two to four concrete things to study or do next, most important "
    "first, naming the concepts and saying how (quiz, re-read a note, ask the tutor).";

def weekly_summary(
    course: str, concepts: list[ConceptStanding], week: WeekActivity
) -> StudySummary by llm(max_tokens=1500);

sem weekly_summary = "Write a student's weekly study summary for one course from their concept "
    "mastery and this week's activity. Use only the concepts and numbers given.";
sem weekly_summary.course = "The course name.";

def ai_problem(e: Exception) -> str;
