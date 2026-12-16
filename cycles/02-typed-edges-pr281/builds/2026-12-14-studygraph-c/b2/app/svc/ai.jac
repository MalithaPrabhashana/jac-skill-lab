"""What StudyGraph asks the language model: reading notes, finding concepts and links, quizzing, grading, tutoring."""

import from stdjac { ByError, ByEvent, Effort }

obj Transcript {
    has text: str,
        legible: bool = True;
}

sem Transcript.text = "Everything readable in the document, as plain text with simple markdown "
    "headings and lists. Formulas as plain text. Empty if nothing is readable.";
sem Transcript.legible = "False when the document holds no readable study material at all.";

def transcribe(document: File, title: str) -> Transcript by llm(
    max_tokens=16000, effort=Effort.LOW
);

sem transcribe = "Transcribe a student's lecture notes faithfully: a PDF, a photo of handwritten "
    "notes, or a photo of a whiteboard. Keep the order, headings, lists and formulas. Fix obvious "
    "OCR noise but never add, explain or summarise anything that is not written there.";
sem transcribe.document = "The uploaded notes.";
sem transcribe.title = "The title the student gave these notes.";

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic term or fact a beginner learns first.";
sem Difficulty.MEDIUM = "Needs some understanding of other concepts.";
sem Difficulty.HARD = "An advanced idea, a mechanism with many steps, or one that combines several "
    "concepts.";

obj ConceptDraft {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        same_as: str = "";
}

sem ConceptDraft.name = "The concept's short name, as the notes call it, in title case unless it "
    "is a symbol or acronym.";
sem ConceptDraft.definition = "One or two sentences defining the concept, using only what the "
    "notes say.";
sem ConceptDraft.difficulty = "How hard the concept is for a student.";
sem ConceptDraft.same_as = "If this concept is one of known_concepts (same idea, maybe another "
    "wording), that exact known name; otherwise empty.";

obj Extraction {
    has concepts: list[ConceptDraft];
}

def extract_concepts(title: str, text: str, known_concepts: list[str]) -> Extraction by llm(
    max_tokens=10000, effort=Effort.LOW, max_output_retries=2
);

sem extract_concepts = "Pull the key concepts a student must learn out of their lecture notes: "
    "terms, processes, structures, laws, formulas and ideas that the notes explain. Use only the "
    "notes. Skip trivia, examples that are not concepts, and course logistics. Usually 4 to 20 "
    "concepts, depending on how much the notes cover. Never list the same idea twice.";
sem extract_concepts.title = "The notes' title.";
sem extract_concepts.text = "The notes' text.";
sem extract_concepts.known_concepts = "Concepts already in this course, from other notes: reuse a "
    "name through same_as when the notes discuss the same idea.";

enum Relation {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem Relation.PREREQUISITE_OF = "The source must be understood before the target can be.";
sem Relation.PART_OF = "The source is a component, stage or subtopic of the target.";
sem Relation.RELATED_TO = "The two are closely connected, but neither is a prerequisite or a part "
    "of the other.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj LinkDraft {
    has source: str,
        target: str,
        relation: Relation,
        reason: str = "";
}

sem LinkDraft.source = "The exact name of one of the given concepts.";
sem LinkDraft.target = "The exact name of another of the given concepts.";
sem LinkDraft.reason = "A short phrase saying why the link holds.";

obj Linking {
    has links: list[LinkDraft];
}

def find_links(
    concepts: list[ConceptBrief], new_concepts: list[str], existing_links: list[str]
) -> Linking by llm(max_tokens=8000, effort=Effort.LOW, max_output_retries=2);

sem find_links = "Link a course's concepts into a knowledge graph. Give the links that involve at "
    "least one of new_concepts: which concepts are prerequisites of others, which are parts of "
    "others, and which are closely related. Only give links the definitions support, never a link "
    "already in existing_links, and never link a concept to itself. Prefer a few meaningful links "
    "per concept over linking everything.";
sem find_links.concepts = "Every concept of the course, with its definition.";
sem find_links.new_concepts = "The concepts just added, whose links are wanted.";
sem find_links.existing_links = "Links already saved, as 'source -> relation -> target'.";

def suggest_links(concepts: list[ConceptBrief], existing_links: list[str]) -> Linking by llm(
    max_tokens=6000, effort=Effort.MEDIUM, max_output_retries=2
);

sem suggest_links = "A student's concept map may be missing links. Suggest up to 8 links between "
    "the given concepts that are not in existing_links and that the definitions clearly support, "
    "especially links that connect separate clusters of the map. Give a short reason for each.";
sem suggest_links.concepts = "Every concept of the course, with its definition.";
sem suggest_links.existing_links = "Links already in the map, as 'source -> relation -> target'.";

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

obj QuizSource {
    has concept: str,
        definition: str,
        kind: QuestionKind,
        difficulty: str,
        notes_excerpt: str;
}

sem QuizSource.kind = "The kind of question to write for this concept.";
sem QuizSource.notes_excerpt = "What the student's own notes say about the concept: the only facts "
    "a question may rely on.";

obj QuestionDraft {
    has concept: str,
        kind: QuestionKind,
        prompt: str,
        options: list[str],
        answer_index: int,
        model_answer: str,
        explanation: str;
}

sem QuestionDraft.concept = "The concept's name exactly as given.";
sem QuestionDraft.prompt = "The question, self-contained, without giving the answer away.";
sem QuestionDraft.options = "For MULTIPLE_CHOICE exactly 4 short options, one correct and three "
    "plausible but wrong according to the notes. Empty for SHORT_ANSWER.";
sem QuestionDraft.answer_index = "For MULTIPLE_CHOICE the index (0 to 3) of the correct option; -1 "
    "for SHORT_ANSWER.";
sem QuestionDraft.model_answer = "The ideal answer in one or two sentences, based only on the "
    "notes.";
sem QuestionDraft.explanation = "One or two sentences explaining why the answer is right, from the "
    "notes.";

obj QuizDraft {
    has questions: list[QuestionDraft];
}

def write_quiz(items: list[QuizSource]) -> QuizDraft by llm(
    max_tokens=12000, effort=Effort.LOW, max_output_retries=2
);

sem write_quiz = "Write a study quiz from a student's own lecture notes: exactly one question per "
    "item, in the same order, of the kind the item asks for. Test understanding (how, why, what "
    "happens, which is which) rather than copying wording, and match the item's difficulty. Use "
    "only facts in the item's notes_excerpt and definition; never test anything the notes do not "
    "say.";
sem write_quiz.items = "The concepts to quiz, each with what the notes say about it.";

obj Grade {
    has score: float,
        right_points: list[str],
        missing_points: list[str],
        feedback: str;
}

sem Grade.score = "0 to 1: 1 for a fully correct and complete answer, about 0.5 for a partly "
    "correct one, 0 for a wrong, irrelevant or empty one.";
sem Grade.right_points = "What the student got right, as short phrases. Empty if nothing.";
sem Grade.missing_points = "What was missing or wrong, as short phrases. Empty if nothing.";
sem Grade.feedback = "One to three encouraging sentences that explain the correct idea using the "
    "notes.";

def grade_answer(
    question: str, model_answer: str, notes_excerpt: str, student_answer: str
) -> Grade by llm(max_tokens=3000, effort=Effort.LOW, max_output_retries=2);

sem grade_answer = "Grade a student's short answer to a quiz question against the model answer and "
    "their notes. Judge the meaning, not the wording, spelling or length. Do not reward facts that "
    "contradict the notes.";
sem grade_answer.notes_excerpt = "What the student's notes say on the topic.";

obj NoteSource {
    has marker: str,
        title: str,
        excerpt: str;
}

obj ChatLine {
    has role: str,
        text: str;
}

def tutor_reply(
    question: str, notes: list[NoteSource], concepts: list[ConceptBrief], earlier: list[ChatLine]
) -> Iterator[ByEvent] by llm(max_tokens=3000, effort=Effort.LOW);

sem tutor_reply = "You are a friendly study tutor inside a student's course. Answer the question "
    "using ONLY the student's notes given here (and the concepts drawn from them); never add facts "
    "from general knowledge. After each sentence or bullet that uses a note, cite it with that "
    "note's marker in square brackets, for example [N2]; cite only markers you were given. If the "
    "notes do not cover the question, or only partly, say plainly that your notes don't cover it "
    "(or which part), and suggest what notes to add, instead of guessing. Keep answers clear and "
    "short: a few sentences or a short bulleted list, with **bold** for key terms. Use earlier "
    "messages only to understand follow-up questions.";
sem tutor_reply.question = "What the student asks now.";
sem tutor_reply.notes = "Excerpts of the student's notes most relevant to the question, each with "
    "the marker to cite it by.";
sem tutor_reply.concepts = "The concepts of the course, from the notes.";
sem tutor_reply.earlier = "The latest messages of this chat, oldest first.";

obj StudyWeek {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem StudyWeek.overview = "Two or three friendly sentences on how the student's week went, naming "
    "concrete concepts and numbers.";
sem StudyWeek.strong = "Up to four strong areas: concept names from the list, each with a few "
    "words why.";
sem StudyWeek.weak = "Up to four weak areas: concept names from the list, each with a few words "
    "why.";
sem StudyWeek.next_steps = "Three or four concrete things to study next, most useful first, using "
    "the app's features (quizzes, concept map, tutor, adding notes).";

def weekly_summary(
    course: str,
    concepts: list[str],
    strong_candidates: list[str],
    quizzes: list[str],
    days_active: int,
) -> StudyWeek by llm(max_tokens=4000, effort=Effort.LOW, max_output_retries=2);

sem weekly_summary = "Write a short weekly study summary for a student's course. Use only the "
    "concepts and quiz results given; never invent concepts. If there is little data, say so "
    "kindly and suggest how to get started.";
sem weekly_summary.concepts = "One line per concept: name, difficulty, mastery percent, reviews, "
    "due date.";
sem weekly_summary.strong_candidates = "The only concepts that may be called strong. If empty, "
    "strong must be empty.";
sem weekly_summary.quizzes = "One line per quiz finished in the last seven days: date and score.";
sem weekly_summary.days_active = "How many of the last seven days the student studied.";

def ai_problem(e: ByError) -> str;
