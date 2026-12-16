"""What StudyGraph asks the language model: reading notes, finding concepts, quizzing, grading and tutoring."""

import from stdjac { ByEvent }

obj Transcript {
    has text: str;
}

sem Transcript.text = "Everything the document says, transcribed faithfully as Markdown, in "
    "reading order. Keep headings, lists, formulas (as plain text) and the meaning of diagrams "
    "(describe each in one or two sentences). Do not add facts that are not in the document.";

def transcribe_document(doc: File, filename: str) -> Transcript by llm(max_tokens=16000);

sem transcribe_document = "Read a student's lecture notes (a PDF, or a photo of handwritten notes "
    "or a whiteboard) and transcribe them as text the student can study from.";
sem transcribe_document.doc = "The uploaded notes.";
sem transcribe_document.filename = "The file's name, a hint at the subject.";

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic term or fact a beginner learns first.";
sem Difficulty.MEDIUM = "Needs some understanding of other ideas in the course.";
sem Difficulty.HARD = "Abstract, multi-step or builds on several other concepts.";

enum RelKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem RelKind.PREREQUISITE_OF = "The source must be understood before the target.";
sem RelKind.PART_OF = "The source is a component, stage or sub-topic of the target.";
sem RelKind.RELATED_TO = "The two are closely connected in the notes, without either of the other "
    "relations.";

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        same_as: str = "";
}

sem FoundConcept.name = "The concept's short name, as a textbook index would list it (1 to 5 "
    "words, singular, Title Case only for proper nouns).";
sem FoundConcept.definition = "One or two sentences defining the concept, using only what the "
    "notes say.";
sem FoundConcept.difficulty = "How hard the concept is for a student.";
sem FoundConcept.same_as = "If this concept is the same as one of the known concepts (a synonym, "
    "abbreviation or plural), that known concept's exact name; otherwise empty.";

def extract_concepts(
    course: str, note_title: str, notes: str, known: list[str]
) -> list[FoundConcept] by llm(max_tokens=8000);

sem extract_concepts = "Find the key concepts a student must learn from this part of their lecture "
    "notes: important terms, processes, principles, people, formulas and structures. Return "
    "between 3 and 20 concepts, most important first, skipping trivial words and examples that are "
    "not ideas in their own right. Use only the notes.";
sem extract_concepts.course = "The course the notes belong to.";
sem extract_concepts.note_title = "The title of the note.";
sem extract_concepts.notes = "The text of the notes.";
sem extract_concepts.known = "Concepts already in the course; reuse a name through same_as when a "
    "concept is the same one.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj FoundLink {
    has source: str,
        target: str,
        kind: RelKind,
        reason: str = "";
}

sem FoundLink.source = "The exact name of the concept the link starts at.";
sem FoundLink.target = "The exact name of the concept the link ends at.";
sem FoundLink.kind = "How the source relates to the target.";
sem FoundLink.reason = "A short sentence saying why, from the notes.";

def link_concepts(
    course: str, concepts: list[ConceptBrief], focus: list[str]
) -> list[FoundLink] by llm(max_tokens=6000);

sem link_concepts = "Find how the course's concepts relate. Give links where at least one end is a "
    "focus concept, using only the exact concept names given. Prefer meaningful prerequisite and "
    "part-of links; use related-to sparingly. Each concept should usually have one to three links. "
    "Never link a concept to itself.";
sem link_concepts.concepts = "Every concept in the course.";
sem link_concepts.focus = "The concepts that were just added or updated.";

def suggest_links(
    course: str, concepts: list[ConceptBrief], existing: list[str], context: str
) -> list[FoundLink] by llm(max_tokens=4000);

sem suggest_links = "Suggest up to 8 links that are missing from the student's concept map: "
    "important relationships the notes support but the map does not have yet. Use only the exact "
    "concept names given, never repeat an existing link, and give a reason for each from the "
    "notes.";
sem suggest_links.existing = "The links the map has, written 'source -> kind -> target'.";
sem suggest_links.context = "Excerpts from the student's notes.";

enum QKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

sem QKind.MULTIPLE_CHOICE = "Four options, exactly one correct.";
sem QKind.SHORT_ANSWER = "The student writes one to three sentences.";

obj QuizSource {
    has concept: str,
        definition: str,
        excerpts: str;
}

obj DraftQuestion {
    has concept: str,
        kind: QKind,
        prompt: str,
        options: list[str] = [],
        answer_index: int = -1,
        model_answer: str = "",
        explanation: str = "";
}

sem DraftQuestion.concept = "The exact name of the concept the question tests.";
sem DraftQuestion.prompt = "The question, answerable from the notes alone.";
sem DraftQuestion.options = "For multiple choice: four short, plausible options. Empty for short "
    "answer.";
sem DraftQuestion.answer_index = "For multiple choice: the index (0 to 3) of the correct option. "
    "-1 for short answer.";
sem DraftQuestion.model_answer = "The ideal answer according to the notes, in one to three "
    "sentences.";
sem DraftQuestion.explanation = "Why the answer is right, citing what the notes say, in one or two "
    "sentences.";

def write_quiz(
    course: str, sources: list[QuizSource], multiple_choice: int, short_answer: int
) -> list[DraftQuestion] by llm(max_tokens=12000);

sem write_quiz = "Write a quiz for a student: exactly one question per source concept, in the "
    "order given, using ONLY facts in the given definitions and note excerpts. Write the given "
    "number of multiple-choice and short-answer questions, mixing them through the quiz. Test "
    "understanding (how, why, what happens if), not just recall of wording. Wrong options must be "
    "plausible but clearly wrong according to the notes. Vary the position of the correct option.";
sem write_quiz.sources = "The concepts to test, each with its definition and excerpts from the "
    "student's notes.";
sem write_quiz.multiple_choice = "How many questions should be multiple choice.";
sem write_quiz.short_answer = "How many questions should be short answer.";

obj Grade {
    has score: float,
        feedback: str,
        got_right: list[str] = [],
        missing: list[str] = [];
}

sem Grade.score = "From 0 to 1: how fully and correctly the answer covers the model answer. 1 is "
    "complete and correct, 0.5 partly right, 0 wrong or blank. Do not penalize spelling or "
    "wording.";
sem Grade.feedback = "Two or three encouraging sentences to the student: what was right, what was "
    "missing or wrong, and the key idea to remember.";
sem Grade.got_right = "The points the student got right, each a short phrase.";
sem Grade.missing = "The points that were missing or wrong, each a short phrase.";

def grade_answer(
    concept: str, question: str, model_answer: str, notes: str, answer: str
) -> Grade by llm(max_tokens=2000);

sem grade_answer = "Grade a student's short answer fairly against the model answer and their own "
    "notes. Accept answers that are correct in other words, or correct and more detailed than the "
    "model answer. Judge only by the notes.";
sem grade_answer.answer = "What the student wrote.";
sem grade_answer.notes = "Excerpts of the student's notes about the concept.";

obj Passage {
    has ref: int,
        note: str,
        text: str;
}

obj PastTurn {
    has role: str,
        text: str;
}

def tutor(
    course: str, question: str, passages: list[Passage], concepts: list[str], recent: list[PastTurn]
) -> Iterator[ByEvent] by llm(max_tokens=2500);

sem tutor = "You are a friendly study tutor. Answer the student's question using ONLY the passages "
    "from their own notes. After each sentence or bullet that uses a passage, cite it with its "
    "number in square brackets, like [2]. Never use outside knowledge, even if you know the "
    "answer. If the passages do not contain the answer, begin your reply with exactly: \"I "
    "couldn't find this in your notes.\" and then, in one sentence, say which related topics the "
    "notes do cover, if any. Keep answers clear and concise, using short paragraphs or bullet "
    "lists, and plain text with **bold** for key terms.";
sem tutor.question = "The student's question.";
sem tutor.passages = "Numbered passages from the student's notes, the only facts you may use.";
sem tutor.concepts = "Names of the key concepts in the course, for context.";
sem tutor.recent = "The last few turns of the conversation, for follow-up questions.";

obj ConceptStanding {
    has name: str,
        mastery: float,
        reviews: int,
        difficulty: str,
        due: str;
}

obj WeekActivity {
    has quizzes: int,
        questions_answered: int,
        average_score: float,
        days_studied: int,
        notes_added: int,
        tutor_questions: int;
}

obj WeeklyReport {
    has overview: str,
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

sem WeeklyReport.overview = "Two or three friendly sentences to the student about their week: what "
    "they did and how their mastery is going overall.";
sem WeeklyReport.strong = "Up to four strong areas, each a short phrase naming the concept: only "
    "concepts with mastery of at least 0.75. If none is that high yet, list up to three of the "
    "highest-mastery studied concepts and end each with \" (getting there)\". Empty if nothing has "
    "been studied.";
sem WeeklyReport.weak = "Up to four weak areas: concepts with low mastery or wrong answers, each a "
    "short phrase naming the concept and what to work on.";
sem WeeklyReport.next_steps = "Three or four concrete next steps for the coming week, such as "
    "which concepts to quiz or re-read, each one short sentence.";

def weekly_summary(
    course: str, concepts: list[ConceptStanding], week: WeekActivity, today: str
) -> WeeklyReport by llm(max_tokens=3000);

sem weekly_summary = "Write a short weekly study summary for a student, using ONLY the given "
    "concept standings and activity. Mastery is from 0 to 1: below 0.4 is weak, 0.4 to 0.75 is "
    "learning, above 0.75 is strong; concepts with 0 reviews have not been studied yet, so they "
    "are neither strong nor weak, but may be good next steps. Name real concepts from the list. If "
    "there was no activity this week, say so kindly and encourage a first quiz. Be encouraging and "
    "specific; never invent concepts or numbers. Write scores and mastery as percentages (0.53 is "
    "53%), never as decimals.";
sem weekly_summary.concepts = "Every concept in the course with its mastery, review count, "
    "difficulty and next review date.";
sem weekly_summary.week = "What the student did in the last seven days.";
sem weekly_summary.today = "Today's date, to judge which reviews are due.";
