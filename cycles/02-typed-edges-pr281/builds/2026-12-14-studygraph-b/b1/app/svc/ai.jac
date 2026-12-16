"""What the language model is asked: reading notes, finding concepts and links, quizzes, grading, tutoring and summaries."""

import from stdjac { ByEvent }

obj Transcript {
    has title: str,
        text: str;
}

sem Transcript.title = "A short descriptive title for these notes, 3 to 8 words.";
sem Transcript.text = "Everything the document says, as clean Markdown: headings, lists, "
    "definitions, formulas as plain text, and each diagram described briefly in [square brackets]. "
    "Nothing that is not in the document.";

def transcribe(document: File, filename: str) -> Transcript by llm(max_tokens=16000);

sem transcribe = "You read a student's lecture notes: a PDF, a photo of handwritten notes, or a "
    "photo of a whiteboard. Transcribe all of the content faithfully so the student can study from "
    "the text. Fix obvious handwriting misreadings only when the meaning is clear. Never add facts "
    "that are not in the document. If the image has no readable study content, return an empty "
    "text.";
sem transcribe.document = "The uploaded notes file.";
sem transcribe.filename = "The file's name as the student uploaded it.";

def title_for(text: str) -> str by llm(max_tokens=200);

sem title_for = "Give a short descriptive title, 3 to 8 words, for these lecture notes. Reply with "
    "the title only.";

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic term or fact a beginner learns first.";
sem Difficulty.MEDIUM = "Needs some understanding of other ideas in the notes.";
sem Difficulty.HARD = "An advanced idea, mechanism or derivation that builds on several others.";

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        same_as: str;
}

sem FoundConcept.name = "The concept's name as a short noun phrase, in Title Case, e.g. 'Cellular "
    "Respiration'.";
sem FoundConcept.definition = "One or two sentences defining it, using only what the notes say.";
sem FoundConcept.same_as = "If this is the same concept as one of the known names (a synonym, "
    "abbreviation, plural or different wording), that known name copied exactly; otherwise an "
    "empty string.";

obj FoundConcepts {
    has concepts: list[FoundConcept];
}

def extract_concepts(notes: str, title: str, known: list[str]) -> FoundConcepts by llm(
    max_tokens=8000
);

sem extract_concepts = "Pull out the key study concepts from a student's lecture notes: the terms, "
    "processes, structures, theories, people and formulas a student must understand for an exam, "
    "usually 4 to 25 depending on length. Each concept is a named idea that would have its own "
    "glossary entry, never a phrase joining two things ('X and Y') or a statement about something. "
    "Skip trivia and generic words. Define each only from the notes. Reuse a known concept name "
    "(via same_as) whenever the notes talk about the same thing, so the course has no duplicates.";
sem extract_concepts.notes = "The notes' text.";
sem extract_concepts.title = "The notes' title.";
sem extract_concepts.known = "Names of concepts the course already has from other notes.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

enum LinkKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem LinkKind.PREREQUISITE_OF = "The source must be understood before the target.";
sem LinkKind.PART_OF = "The source is a component, stage, type or member of the target.";
sem LinkKind.RELATED_TO = "The two are closely connected in another way (cause, contrast, use).";

obj FoundLink {
    has source: str,
        target: str,
        kind: LinkKind,
        reason: str;
}

sem FoundLink.source = "A concept name copied exactly from the list.";
sem FoundLink.target = "Another concept name copied exactly from the list.";
sem FoundLink.reason = "A few words on why they are linked.";

obj FoundLinks {
    has links: list[FoundLink];
}

def find_links(notes: str, concepts: list[ConceptBrief], focus: list[str]) -> FoundLinks by llm(
    max_tokens=6000
);

sem find_links = "Find how the study concepts relate to each other, as supported by the notes or "
    "the definitions. Every link joins two different concepts from the list, and at least one end "
    "is a focus concept. Link focus concepts to concepts from earlier notes too when they are "
    "connected. Prefer the most informative kind. Give each focus concept at least one link where "
    "the material supports it; do not invent relationships.";
sem find_links.notes = "The notes the focus concepts came from.";
sem find_links.concepts = "Every concept of the course, by name and definition.";
sem find_links.focus = "The concepts just taken from these notes.";

def suggest_links(concepts: list[ConceptBrief], existing: list[str]) -> FoundLinks by llm(
    max_tokens=4000
);

sem suggest_links = "A student's concept map is missing links. Suggest up to 12 meaningful links "
    "between the listed concepts that are not already present, especially for concepts with few or "
    "no links. Only suggest links a teacher would agree with given the definitions.";
sem suggest_links.existing = "Links already on the map, written 'source -> target (kind)'.";

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

sem QuestionKind.MULTIPLE_CHOICE = "Four options, exactly one correct.";
sem QuestionKind.SHORT_ANSWER = "The student writes one to three sentences.";

obj QuizMaterial {
    has concept: str,
        definition: str,
        excerpts: list[str];
}

obj WrittenQuestion {
    has concept: str,
        kind: QuestionKind,
        question: str,
        options: list[str],
        correct_option: int,
        model_answer: str,
        explanation: str;
}

sem WrittenQuestion.concept = "The concept this question tests, copied exactly from the material.";
sem WrittenQuestion.options = "For multiple choice: four plausible options, without letters or "
    "numbers in front. For short answer: an empty list.";
sem WrittenQuestion.correct_option = "For multiple choice: the 0-based index of the correct "
    "option. For short answer: -1.";
sem WrittenQuestion.model_answer = "The ideal answer according to the notes, in one to three "
    "sentences.";
sem WrittenQuestion.explanation = "Why the answer is right, citing what the notes say, in one or "
    "two sentences.";

obj WrittenQuiz {
    has questions: list[WrittenQuestion];
}

def write_quiz(materials: list[QuizMaterial], short_answers: int) -> WrittenQuiz by llm(
    max_tokens=9000
);

sem write_quiz = "Write a study quiz with exactly one question per concept in the material, in the "
    "same order. Base every question, option and answer only on the given definitions and note "
    "excerpts, never on outside knowledge. Test understanding, not just recall of wording, and "
    "vary how questions are phrased (do not start every question with 'according to the notes'). "
    "Multiple-choice distractors must be plausible but clearly wrong according to the notes, and "
    "the correct option's position should vary.";
sem write_quiz.materials = "The concepts to test, each with its definition and excerpts from the "
    "student's notes.";
sem write_quiz.short_answers = "How many of the questions should be short answer; the rest are "
    "multiple choice. Use short answer for the concepts that need explaining.";

obj Grade {
    has score: float,
        right: str,
        missing: str,
        feedback: str;
}

sem Grade.score = "From 0.0 (wrong or blank) to 1.0 (complete and correct), in steps of 0.1. Judge "
    "meaning, not wording or spelling.";
sem Grade.right = "What the student got right, in one sentence; empty if nothing.";
sem Grade.missing = "What was missing or wrong, in one sentence; empty if nothing.";
sem Grade.feedback = "One or two encouraging sentences telling the student how to improve, based "
    "on the notes.";

def grade_answer(question: str, model_answer: str, notes: list[str], answer: str) -> Grade by llm(
    max_tokens=1500
);

sem grade_answer = "Grade a student's short answer to a study question fairly, using only the "
    "model answer and the notes as the standard. Accept correct answers in different words. An "
    "answer that is off-topic, empty or only repeats the question scores 0.";
sem grade_answer.notes = "Excerpts from the student's notes about the concept.";
sem grade_answer.answer = "What the student wrote.";

obj Source {
    has note: str,
        excerpt: str;
}

sem Source.note = "The title of the student's note this excerpt comes from.";

obj PastTurn {
    has role: str,
        text: str;
}

def tutor(
    question: str, sources: list[Source], concepts: list[str], recent: list[PastTurn]
) -> Iterator[ByEvent] by llm(
    max_tokens=1800,
    system_prompt="You are StudyGraph's tutor. You may only use the student's own notes given as "
        "sources in this turn; never use outside knowledge, even if you know the answer.",
);

sem tutor = "Answer the student's question using only the excerpts from their notes in `sources`. "
    "After each statement you take from a source, cite it as [[Note title]] with the note's exact "
    "title. Be clear and concise, as a friendly tutor: short paragraphs or bullet points, and "
    "**bold** for key terms. If the sources do not contain the answer at all, say plainly that "
    "their notes do not cover this, starting with 'Your notes don't cover this', and do not guess; "
    "then suggest a related concept from `concepts` only if one is genuinely relevant. If the "
    "notes cover only part of the question, answer that part with citations and say clearly which "
    "part the notes don't cover. Follow-up questions may refer to the recent turns.";
sem tutor.question = "What the student asked.";
sem tutor.sources = "The most relevant excerpts from the student's notes; may be empty.";
sem tutor.concepts = "Names of the concepts in this course, for suggesting related topics.";
sem tutor.recent = "The last turns of this conversation, oldest first, for follow-up questions.";

obj ConceptStat {
    has name: str,
        mastery: float,
        reviews: int,
        last_score: float;
}

sem ConceptStat.mastery = "0 to 1; meaningless when reviews is 0 (never quizzed).";
sem ConceptStat.last_score = "Score of the latest answer, 0 to 1, or -1 if never quizzed.";

obj StudySummary {
    has headline: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem StudySummary.headline = "One or two encouraging sentences on how this week went.";
sem StudySummary.strong = "Up to 4 strong areas, each with a few words why. Only concepts with "
    "mastery of at least 0.75 count as strong; leave empty if there are none.";
sem StudySummary.weak = "Up to 4 weak areas that need work (quizzed concepts with mastery below "
    "0.6), each with a few words why.";
sem StudySummary.next_steps = "2 to 4 concrete things to study next, in order.";

def summarize_week(
    course: str,
    concepts: list[ConceptStat],
    quizzes_this_week: int,
    answers_this_week: int,
    average_score: float,
    streak_days: int,
) -> StudySummary by llm(max_tokens=1500);

sem summarize_week = "Write a short weekly study summary for a student, based only on these "
    "statistics from their study app. Group related concepts into themes where it helps. "
    "Never-quizzed concepts are not weak areas but can be suggested as next steps. Be specific and "
    "encouraging.";
