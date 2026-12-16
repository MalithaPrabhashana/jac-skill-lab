"""What the language model is asked: reading notes, finding concepts and links, quizzing, grading, tutoring, summaries.

Each function here is answered by the project's `llm` plugin (OpenAI, set in jac.toml). The
callers catch `ByError` and turn it into a message the student sees with a retry button."""

import from stdjac { ByEvent, Message }

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic fact or term a beginner learns first.";
sem Difficulty.MEDIUM = "An idea that needs some understanding of other concepts.";
sem Difficulty.HARD = "A demanding idea: a mechanism, derivation or subtle distinction.";

enum RelationKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem RelationKind.PREREQUISITE_OF = "The source must be understood before the target.";
sem RelationKind.PART_OF = "The source is a component, stage or sub-topic of the target.";
sem RelationKind.RELATED_TO = "The two are closely connected, without either relation above.";

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

obj Transcription {
    has title: str,
        text: str;
}

sem Transcription.title = "A short title for the notes, from their heading or topic.";
sem Transcription.text = "Everything the notes say, as plain text, in reading order.";

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty;
}

sem FoundConcept.name = "The concept's usual name, in title case, two to five words.";
sem FoundConcept.definition = "One or two sentences defining it, using only what the notes say.";

obj Extraction {
    has concepts: list[FoundConcept];
}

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

sem FoundRelation.source = "The exact name of the first concept, as given.";
sem FoundRelation.target = "The exact name of the second concept, as given.";
sem FoundRelation.reason = "Why the link holds, in under fifteen words.";

obj Relations {
    has relations: list[FoundRelation];
}

obj SameConcept {
    has new_name: str,
        existing_name: str,
        same_meaning: bool;
}

sem SameConcept.same_meaning = "True only if both names denote exactly the same idea (synonym, "
    "abbreviation or rewording). False if one is a part, stage, example, cause or effect of the "
    "other.";

obj Duplicates {
    has matches: list[SameConcept];
}

obj Excerpt {
    has note: str,
        text: str;
}

obj QuizTarget {
    has concept: str,
        definition: str,
        difficulty: str,
        kind: QuestionKind;
}

obj DraftQuestion {
    has concept: str,
        kind: QuestionKind,
        prompt: str,
        choices: list[str],
        correct_choice: int,
        reference_answer: str;
}

sem DraftQuestion.concept = "The exact concept name this question tests.";
sem DraftQuestion.prompt = "The question, answerable from the notes alone.";
sem DraftQuestion.choices = "For multiple choice, exactly four plausible options; empty for short "
    "answer.";
sem DraftQuestion.correct_choice = "Index 0-3 of the right option; -1 for short answer.";
sem DraftQuestion.reference_answer = "A model answer in one to three sentences, grounded in the "
    "notes.";

obj DraftQuiz {
    has questions: list[DraftQuestion];
}

obj Grade {
    has score: float,
        verdict: str,
        right: str,
        missing: str;
}

sem Grade.score = "From 0.0 (wrong or blank) to 1.0 (complete and correct); partial credit in "
    "between.";
sem Grade.verdict = "One short sentence of overall feedback addressed to the student.";
sem Grade.right = "What the answer got right; empty if nothing.";
sem Grade.missing = "What was missing or wrong, compared with the notes; empty if nothing.";

obj ConceptStat {
    has name: str,
        mastery: float,
        reviews: int,
        last_score: float;
}

obj WeekStats {
    has quizzes: int,
        questions: int,
        average_score: float,
        days_active: int;
}

obj WeeklyReport {
    has headline: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem WeeklyReport.headline = "One encouraging sentence summing up the week.";
sem WeeklyReport.strong = "Up to four concept names the student is strong in: only concepts with "
    "mastery of at least 0.6 or a last score of at least 0.8. Leave empty if there are none.";
sem WeeklyReport.weak = "Up to four concept names that need the most work: low mastery, quizzed "
    "and scored badly first.";
sem WeeklyReport.next_steps = "Two to four concrete things to study next, each one sentence.";

def transcribe_image(image: File) -> Transcription by llm(max_tokens=8000);

sem transcribe_image = "Read these lecture notes, which may be handwritten or a photo of a "
    "whiteboard, and transcribe them faithfully. Describe diagrams briefly in words. Do not add "
    "facts that are not there.";
sem transcribe_image.image = "A photo or scan of notes.";

def transcribe_pdf(document: File) -> Transcription by llm(max_tokens=12000);

sem transcribe_pdf = "Transcribe the text of these lecture notes (a scanned PDF) faithfully, in "
    "reading order. Do not add facts that are not there.";

def extract_concepts(title: str, text: str) -> Extraction by llm(max_tokens=6000);

sem extract_concepts = "Find the key concepts a student must learn from these lecture notes: "
    "terms, processes, structures, laws and ideas. Return between 3 and 15, the most important "
    "first. Skip trivia, people's names (unless a law or theory is named after them) and course "
    "logistics. Definitions use only what the notes say.";
sem extract_concepts.title = "The note's title.";
sem extract_concepts.text = "The note's text.";

def find_duplicates(
    new_concepts: list[ConceptBrief], existing: list[ConceptBrief]
) -> Duplicates by llm();

sem find_duplicates = "Some concepts were just found in a new note; others already exist in the "
    "course. List ONLY the new concepts that are the very same idea as an existing one: a synonym, "
    "an abbreviation, a plural or a different wording (e.g. 'Krebs Cycle' and 'Citric Acid "
    "Cycle'). A concept that is a part, stage, step, example or consequence of another is NOT a "
    "duplicate (e.g. 'Glycolysis' is not 'Cellular Respiration'). Most new concepts have no "
    "duplicate: an empty list is a normal answer. Use exact names as given.";

def find_relations(
    concepts: list[ConceptBrief], focus: list[str], excerpt: str
) -> Relations by llm(max_tokens=5000);

sem find_relations = "Find how these course concepts relate. Each relation links two different "
    "concepts by their exact names, with at least one of them among `focus`. Prefer the most "
    "specific kind. Give only relations the notes support; between 0 and 20.";
sem find_relations.concepts = "Every concept of the course.";
sem find_relations.focus = "The concepts just added from a new note.";
sem find_relations.excerpt = "The start of the new note, for context.";

def suggest_links(concepts: list[ConceptBrief], existing_links: list[str]) -> Relations by llm(
    max_tokens=5000
);

sem suggest_links = "A student's concept map may be missing links. Suggest up to 8 meaningful "
    "relations between these concepts that are NOT already in `existing_links` (in either "
    "direction). Use exact concept names.";
sem suggest_links.existing_links = "Links already on the map, as 'source -> target'.";

def write_quiz(targets: list[QuizTarget], excerpts: list[Excerpt]) -> DraftQuiz by llm(
    max_tokens=9000
);

sem write_quiz = "Write one quiz question for each target concept, of the kind the target asks "
    "for, in the order given. Base every question and answer only on the excerpts from the "
    "student's own notes and the definitions given; never use outside facts. Multiple-choice "
    "questions have four options with one clearly correct; distractors are plausible. Short-answer "
    "questions ask the student to explain, compare or apply, answerable in one to three sentences.";
sem write_quiz.excerpts = "Excerpts from the student's notes, labelled by note title.";

def grade_answer(
    question: str, concept: str, reference_answer: str, excerpts: list[Excerpt], student_answer: str
) -> Grade by llm();

sem grade_answer = "Grade a student's short answer fairly against the reference answer and the "
    "student's notes. Accept different wording that means the same. Be encouraging and specific.";

def tutor(
    question: str,
    course: str,
    excerpts: list[Excerpt],
    concepts: list[ConceptBrief],
    history: list[Message],
) -> Iterator[ByEvent] by llm(
    conversation=history,
    max_tokens=2500,
    system_prompt="You are StudyGraph's tutor. Answer ONLY from the student's own notes (the "
        "excerpts) and the course concepts given. After each statement drawn from a note, cite it "
        "as [Note: <exact note title>]. If the notes do not cover the question, say plainly that "
        "your notes don't cover it and suggest what to add; never guess or use outside knowledge. "
        "Be clear and concise, use short paragraphs or bullet points, and use Markdown sparingly "
        "(bold and bullets only).",
);

sem tutor = "Answer the student's question about their course.";
sem tutor.excerpts = "The most relevant excerpts of the student's notes, each labelled with its "
    "note title.";
sem tutor.concepts = "Concepts extracted from the student's notes.";

def write_weekly(
    course: str, week: WeekStats, concepts: list[ConceptStat]
) -> WeeklyReport by llm();

sem write_weekly = "Write a student's weekly study summary for one course from their quiz results "
    "and concept mastery (0 = weak, 1 = mastered; reviews = times quizzed). Be specific, warm and "
    "brief. If they have not studied yet, say how to start.";

def ai_reason(e: Exception) -> str;
