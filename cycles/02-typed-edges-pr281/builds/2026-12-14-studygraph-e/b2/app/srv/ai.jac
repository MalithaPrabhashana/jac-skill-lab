"""What the language model is asked: reading notes, linking concepts, quizzes, grading, tutoring and summaries."""

import from stdjac { ByEvent, Message }

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic term or fact a beginner can learn from one sentence.";
sem Difficulty.MEDIUM = "An idea that needs understanding of a mechanism or of other concepts.";
sem Difficulty.HARD = "An advanced idea, a multi-step process, or one that combines several "
    "concepts.";

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty;
}

sem FoundConcept.name = "The concept's short canonical name, 1 to 5 words, in Title Case, such as "
    "'Osmosis' or 'Sodium-Potassium Pump'. When the concept is one of the known concepts, use that "
    "known name exactly.";
sem FoundConcept.definition = "A clear definition in one or two sentences, written for a student, "
    "using only what the notes say.";
sem FoundConcept.difficulty = "How hard the concept is for a student meeting it in this course.";

obj ConceptList {
    has concepts: list[FoundConcept];
}

sem ConceptList.concepts = "The key concepts, most important first, with no duplicates.";

def extract_concepts(note_title: str, text: str, known_concepts: list[str]) -> ConceptList by llm(
    max_tokens=6000, max_output_retries=2
);

sem extract_concepts = "You build a study knowledge graph from a student's own lecture notes. "
    "Extract the key concepts a student must understand from this text: terms, processes, "
    "structures, laws, theories and methods. Take 4 to 20 concepts depending on how much the text "
    "covers, skipping trivia, people's names and course logistics. Base every definition only on "
    "the text. If a concept is the same idea as one of the known concepts (even if worded "
    "differently, abbreviated, or singular versus plural), return it under the known concept's "
    "exact name instead of making a new one.";
sem extract_concepts.note_title = "The title of the note the text comes from.";
sem extract_concepts.text = "The text of the student's notes.";
sem extract_concepts.known_concepts = "Concepts already in this course's graph, from other notes.";

enum RelationKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem RelationKind.PREREQUISITE_OF = "The source must be understood before the target can be: source "
    "is a prerequisite of target.";
sem RelationKind.PART_OF = "The source is a component, stage, step or subtype of the target.";
sem RelationKind.RELATED_TO = "The two are closely connected in another way, such as being "
    "contrasted, causing one another, or used together.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj FoundRelation {
    has source: str,
        target: str,
        kind: RelationKind,
        reason: str;
}

sem FoundRelation.source = "The exact name of the source concept, copied from the list given.";
sem FoundRelation.target = "The exact name of the target concept, copied from the list given.";
sem FoundRelation.reason = "One short sentence saying why the link holds, based on the notes.";

obj RelationList {
    has relations: list[FoundRelation];
}

def find_relations(concepts: list[ConceptBrief], text: str) -> RelationList by llm(
    max_tokens=5000, max_output_retries=2
);

sem find_relations = "Link the concepts of a student's study graph. Using the notes text and the "
    "concepts' definitions, list the meaningful relationships between pairs of the given concepts: "
    "'prerequisite of', 'part of' or 'related to'. Only use concept names from the list, exactly "
    "as written. Do not link a concept to itself, do not give the same pair twice, and only "
    "include links the notes support. Most concepts should get at least one link.";
sem find_relations.concepts = "The concepts that may be linked.";
sem find_relations.text = "The notes the concepts come from.";

def suggest_missing_links(
    concepts: list[ConceptBrief], existing_links: list[str]
) -> RelationList by llm(max_tokens=4000, max_output_retries=2);

sem suggest_missing_links = "A student's concept map is missing some links. Suggest up to 10 new, "
    "useful relationships between the given concepts that are not among the existing links: "
    "especially for concepts with few or no links, and prerequisites that help decide what to "
    "study first. Only use concept names exactly as given, never link a concept to itself, and "
    "never repeat an existing link in either direction.";
sem suggest_missing_links.concepts = "Every concept in the course.";
sem suggest_missing_links.existing_links = "The links the map already has, as 'source -> kind -> "
    "target'.";

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

sem QuestionKind.MULTIPLE_CHOICE = "Four options, exactly one correct.";
sem QuestionKind.SHORT_ANSWER = "The student writes an answer of one to three sentences.";

obj QuizSource {
    has concept_id: str,
        name: str,
        definition: str,
        difficulty: str,
        excerpt: str,
        kind: QuestionKind;
}

obj DraftQuestion {
    has concept_id: str,
        kind: QuestionKind,
        prompt: str,
        options: list[str],
        correct_option: int,
        model_answer: str,
        explanation: str;
}

sem DraftQuestion.concept_id = "The concept_id of the source this question tests, copied exactly.";
sem DraftQuestion.kind = "The kind the source asks for.";
sem DraftQuestion.prompt = "The question, clear and self-contained, testing understanding rather "
    "than wording.";
sem DraftQuestion.options = "For multiple choice: exactly 4 short options, one correct and three "
    "plausible but wrong. For short answer: an empty list.";
sem DraftQuestion.correct_option = "For multiple choice: the 0-based index of the correct option. "
    "For short answer: -1.";
sem DraftQuestion.model_answer = "The ideal answer, in one to three sentences, taken from the "
    "notes.";
sem DraftQuestion.explanation = "Why the correct answer is right, in one or two sentences, based "
    "on the notes.";

obj QuizDraft {
    has questions: list[DraftQuestion];
}

def write_quiz(sources: list[QuizSource]) -> QuizDraft by llm(
    max_tokens=8000, max_output_retries=2
);

sem write_quiz = "Write a quiz for a student from their own lecture notes. Write exactly one "
    "question for each source, in the same order, of the kind the source asks for. Base every "
    "question, option and answer only on the source's definition and excerpt from the notes: never "
    "on outside knowledge. Match the question's depth to the concept's difficulty. Vary the "
    "position of the correct option.";
sem write_quiz.sources = "The concepts to test, each with its definition and an excerpt of the "
    "student's notes.";

obj Grade {
    has score: float,
        correct_points: str,
        missing_points: str,
        feedback: str;
}

sem Grade.score = "From 0.0 (wrong or blank) to 1.0 (complete and correct); partial credit for "
    "partly right answers.";
sem Grade.correct_points = "What you (the student) got right, in one sentence addressed to the "
    "student as 'you'; empty if nothing.";
sem Grade.missing_points = "What is missing or wrong, in one sentence addressed to the student as "
    "'you'; empty if nothing.";
sem Grade.feedback = "One or two encouraging sentences of feedback that teach the missing point, "
    "addressed to the student as 'you'.";

def grade_answer(
    question: str, model_answer: str, notes_excerpt: str, student_answer: str
) -> Grade by llm(max_tokens=800, max_output_retries=2);

sem grade_answer = "Grade a student's short answer fairly against the model answer and their "
    "notes. Judge meaning, not wording or spelling. An answer that is correct but phrased "
    "differently earns full marks.";

obj NoteChunk {
    has note: str,
        text: str;
}

def tutor_answer(
    question: str, notes: list[NoteChunk], concepts: list[ConceptBrief], history: list[Message]
) -> Iterator[ByEvent] by llm(
    conversation=history,
    max_tokens=1500,
    system_prompt="You are StudyGraph's tutor. You answer a student's questions using ONLY the "
        "excerpts of their own notes and the concept list given with each question. Never use "
        "outside knowledge, even if you know the answer. After each sentence or point that uses a "
        "note, cite it with the note's exact title in square brackets, for example [Lecture 3]. If "
        "the notes do not cover the question, or only partly, say plainly that your notes don't "
        "cover it (or which part they don't cover) instead of guessing, and suggest what kind of "
        "material the student could add. In that case never state, hint at or name the answer "
        "itself, not even as an example. Be clear, friendly and concise: short paragraphs, and '- "
        "' bullets for lists. Do not use markdown headings, bold or tables.",
);

sem tutor_answer = "Answer the student's question from their notes, citing each note used by its "
    "title in square brackets.";
sem tutor_answer.question = "What the student asked.";
sem tutor_answer.notes = "Excerpts of the student's notes most relevant to the question, each with "
    "its note's title.";
sem tutor_answer.concepts = "Concepts in the student's course, with definitions taken from their "
    "notes.";

obj Transcript {
    has readable: bool,
        text: str;
}

sem Transcript.readable = "False when the file holds no legible study notes (blank, blurry, or "
    "unrelated).";
sem Transcript.text = "The full transcription as clean plain text: headings on their own lines, '- "
    "' bullets, formulas written out in plain text, and diagrams described briefly in [brackets]. "
    "Empty when not readable.";

def transcribe_notes(document: File, title: str) -> Transcript by llm(
    max_tokens=12000, max_output_retries=1
);

sem transcribe_notes = "Transcribe a student's lecture notes from a photo or scanned document: "
    "handwriting, a whiteboard, slides or a printed page. Copy everything the notes say, "
    "faithfully and in reading order, fixing only obvious spelling slips. Do not add information "
    "that is not in the notes.";
sem transcribe_notes.document = "The photo or scan of the notes.";
sem transcribe_notes.title = "The title the student gave the note.";

obj ConceptStat {
    has name: str,
        mastery: float,
        reviews: int,
        level: str,
        difficulty: str;
}

obj SummaryDraft {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem SummaryDraft.overview = "Two or three encouraging sentences on how the week went, addressed to "
    "the student as 'you'.";
sem SummaryDraft.strong = "Up to 5 strong areas: concept names or themes the student has mastered, "
    "each with a few words why.";
sem SummaryDraft.weak = "Up to 5 weak areas: concepts or themes with low mastery or not yet "
    "reviewed, each with a few words why.";
sem SummaryDraft.next_steps = "3 to 5 concrete things to study next, in order, naming concepts and "
    "starting with prerequisites of weak concepts.";

def weekly_summary(
    course: str,
    concepts: list[ConceptStat],
    quizzes_this_week: int,
    average_score: float,
    streak_days: int,
) -> SummaryDraft by llm(max_tokens=1500, max_output_retries=2);

sem weekly_summary = "Write a student's weekly study summary for one course from their progress "
    "data: strong areas, weak areas and what to study next. Only mention concepts from the list. "
    "If they haven't been quizzed yet, say so and suggest starting a quiz.";
sem weekly_summary.concepts = "Every concept with its mastery (0 to 1), number of reviews, level "
    "and difficulty.";

def ai_reason(e: Exception) -> str;
