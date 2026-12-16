import from stdjac { ByEvent, Message }

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic term or fact a beginner learns first.";
sem Difficulty.MEDIUM = "Needs some understanding of other ideas.";
sem Difficulty.HARD = "Abstract, multi-step or builds on several other concepts.";

enum RelationKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem RelationKind.PREREQUISITE_OF = "The source must be understood before the target can be.";
sem RelationKind.PART_OF = "The source is a component, sub-type or stage of the target.";
sem RelationKind.RELATED_TO = "The two are closely connected, contrasted or used together.";

enum QuestionKind {
    MCQ,
    SHORT,
}

sem QuestionKind.MCQ = "Multiple choice with exactly four options and one correct option.";
sem QuestionKind.SHORT = "Short answer the student writes in one to three sentences.";

obj Transcript {
    has title: str,
        text: str;
}

sem Transcript.title = "A short descriptive title for the notes, at most eight words.";
sem Transcript.text = "Everything the document says, transcribed faithfully as plain text with "
    "headings and bullet points kept. Describe diagrams briefly in square brackets.";

obj ExtractedConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty;
}

sem ExtractedConcept.name = "The concept's name, in Title Case, two to five words, as the notes "
    "name it. Reuse an existing concept name exactly when it is the same idea.";
sem ExtractedConcept.definition = "One or two sentences defining it, using only what the notes say.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj ExtractedRelation {
    has source: str,
        target: str,
        kind: RelationKind;
}

sem ExtractedRelation.source = "Exactly one of the given concept names.";
sem ExtractedRelation.target = "Exactly one of the given concept names, different from the source.";

obj SuggestedRelation {
    has source: str,
        target: str,
        kind: RelationKind,
        reason: str;
}

sem SuggestedRelation.source = "Exactly one of the given concept names.";
sem SuggestedRelation.target = "Exactly one of the given concept names, different from the source.";
sem SuggestedRelation.reason = "One short sentence on why they are linked, based on the notes.";

obj QuizContext {
    has concept: str,
        definition: str,
        difficulty: str,
        mastery: float,
        notes_excerpt: str;
}

sem QuizContext.notes_excerpt = "Text from the student's own notes about this concept.";

obj DraftQuestion {
    has concept: str,
        kind: QuestionKind,
        prompt: str,
        choices: list[str],
        answer_index: int,
        model_answer: str,
        explanation: str;
}

sem DraftQuestion.concept = "The concept this question tests, exactly as given.";
sem DraftQuestion.prompt = "The question, answerable from the notes excerpt alone.";
sem DraftQuestion.choices = "For MCQ: exactly four plausible options, one correct. For SHORT: an "
    "empty list.";
sem DraftQuestion.answer_index = "For MCQ: the 0-based index of the correct option. For SHORT: 0.";
sem DraftQuestion.model_answer = "The ideal answer according to the notes.";
sem DraftQuestion.explanation = "One or two sentences explaining the correct answer, citing the "
    "notes.";

obj Grade {
    has score: float,
        right_points: list[str],
        missing_points: list[str],
        feedback: str;
}

sem Grade.score = "From 0.0 (wrong or blank) to 1.0 (complete and correct). Partial credit for "
    "partly right answers.";
sem Grade.right_points = "What the student got right, as short phrases. Empty if nothing.";
sem Grade.missing_points = "What was missing or wrong, as short phrases. Empty if nothing.";
sem Grade.feedback = "Two sentences of encouraging, specific feedback addressed to the student as "
    "'you'.";

obj SourceChunk {
    has tag: str,
        note_title: str,
        text: str;
}

sem SourceChunk.tag = "The citation tag for this excerpt, such as S1.";

obj ConceptStat {
    has name: str,
        mastery: float,
        reviews: int,
        last_score: float,
        due: str;
}

sem ConceptStat.mastery = "0.0 weak to 1.0 strong.";
sem ConceptStat.last_score = "The last quiz score from 0 to 1, or -1 if never quizzed.";

obj WeeklyReport {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem WeeklyReport.overview = "Two or three friendly sentences summarising the student's week, "
    "addressed as 'you'.";
sem WeeklyReport.strong = "At most six concepts or areas the student is strong in. Empty if none "
    "yet.";
sem WeeklyReport.weak = "At most six concepts or areas that most need work, grouped where possible.";
sem WeeklyReport.next_steps = "Three to five concrete things to study next, most important first.";

def transcribe(document: File, filename: str) -> Transcript by llm(
    max_tokens=16000, max_output_retries=2
);

sem transcribe = "Read a student's lecture notes (a PDF, a photo of handwritten notes or a "
    "whiteboard) and transcribe all of their content as text. If handwriting is unclear, give your "
    "best reading. Do not add information that is not in the document.";
sem transcribe.filename = "The file's name, a hint for the title.";

def extract_concepts(
    note_title: str, text: str, existing: list[str]
) -> list[ExtractedConcept] by llm(max_tokens=8000, max_output_retries=2);

sem extract_concepts = "Pull out the key concepts a student should learn from these lecture notes: "
    "usually 4 to 15, the important ideas, terms, processes and principles, not trivia. Use only "
    "what the notes say. When a concept is the same idea as one in the existing list, use that "
    "existing name exactly.";
sem extract_concepts.existing = "Names of concepts already in this course.";

def find_relations(concepts: list[ConceptBrief], notes_text: str) -> list[ExtractedRelation] by llm(
    max_tokens=6000, max_output_retries=2
);

sem find_relations = "Find how these concepts relate: which is a prerequisite of which, which is "
    "part of which, and which are related. Only give links supported by the notes or by clear "
    "subject logic. Use each concept's name exactly. Prefer a connected map, but never invent weak "
    "links.";
sem find_relations.notes_text = "Excerpts of the student's notes.";

def suggest_links(
    concepts: list[ConceptBrief], existing_links: list[str], notes_text: str
) -> list[SuggestedRelation] by llm(max_tokens=4000, max_output_retries=2);

sem suggest_links = "Suggest up to 8 links missing from this concept map, ones not already in the "
    "existing links (in either direction). Focus on concepts with few or no links. Use names "
    "exactly as given.";
sem suggest_links.existing_links = "Links already present, written 'source -> kind -> target'.";

def write_quiz(items: list[QuizContext]) -> list[DraftQuestion] by llm(
    max_tokens=10000, max_output_retries=2
);

sem write_quiz = "Write one quiz question per concept for a student, based only on their notes "
    "excerpt. Mix the kinds: about 60% MCQ and 40% SHORT; prefer SHORT for HARD concepts and for "
    "concepts with mastery above 0.5. Wrong MCQ options must be plausible but clearly wrong "
    "according to the notes. Never ask about anything the excerpt does not cover.";

def grade_answer(
    question: str, model_answer: str, student_answer: str, notes_excerpt: str
) -> Grade by llm(max_tokens=2000, max_output_retries=2);

sem grade_answer = "Grade a student's short answer fairly against the model answer and their "
    "notes. Accept answers that are correct in their own words. Be specific about what was right "
    "and what was missing.";

def tutor_reply(
    question: str,
    sources: list[SourceChunk],
    concepts: list[str],
    course: str,
    history: list[Message],
) -> Iterator[ByEvent] by llm(max_tokens=3000, conversation=history);

sem tutor_reply = "You are a friendly study tutor. Answer the student's question using ONLY the "
    "given sources, which are excerpts of their own notes. After each claim cite the source tag in "
    "square brackets, such as [S1]. If the sources do not contain the answer, say clearly that "
    "their notes don't cover it, cite nothing, and suggest what they might add; never answer from "
    "general knowledge. Keep answers concise and clear; use short paragraphs or bullet points.";
sem tutor_reply.concepts = "The concepts in the student's concept map for this course.";
sem tutor_reply.course = "The course name.";

def weekly_report(
    course: str, concepts: list[ConceptStat], quizzes_this_week: int, avg_score: float, streak: int
) -> WeeklyReport by llm(max_tokens=3000, max_output_retries=2);

sem weekly_report = "Write a short weekly study summary for a student: what they are strong at, "
    "what is weak, and what to study next. Base it only on the data given. Concepts never quizzed "
    "count as not yet learned.";
