"""What the language model is asked: read notes, find concepts and links, write and grade quizzes, tutor, summarise."""

import from stdjac { ByEvent, Effort }

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

enum Relation {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

obj Reading {
    has title: str,
        text: str,
        readable: bool;
}

obj NewConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty;
}

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj FoundLink {
    has source: str,
        target: str,
        relation: Relation;
}

obj SuggestedLink {
    has source: str,
        target: str,
        relation: Relation,
        reason: str;
}

obj QuizConcept {
    has name: str,
        definition: str,
        difficulty: str,
        mastery: float,
        excerpt: str;
}

obj WrittenQuestion {
    has concept: str,
        kind: QuestionKind,
        prompt: str,
        options: list[str],
        correct_option: int,
        reference_answer: str,
        explanation: str;
}

obj Grade {
    has score: float,
        correct: bool,
        feedback: str;
}

obj Excerpt {
    has label: str,
        note: str,
        text: str;
}

obj Turn {
    has role: str,
        text: str;
}

obj ConceptStat {
    has name: str,
        mastery: float,
        reviews: int;
}

obj StudyStats {
    has quizzes_this_week: int,
        answers_this_week: int,
        average_score_this_week: float,
        streak_days: int,
        concepts: list[ConceptStat];
}

obj WeeklySummary {
    has headline: str,
        strong_areas: list[str],
        weak_areas: list[str],
        next_steps: list[str];
}

def explain(e: Exception) -> str;

def read_notes(document: File, filename: str) -> Reading by llm(
    max_tokens=24000, effort=Effort.LOW
);

sem read_notes = "Transcribe a student's lecture notes into clean plain text. The document is a "
    "PDF, or a photo of\n"
    "handwritten notes, a slide or a whiteboard. Keep every piece of content, in reading order; "
    "use short headings\n"
    "and '-' bullets; write formulas in plain text; describe a diagram in one line in [square "
    "brackets]. Do not\n"
    "add facts that are not in the document. Set readable to false, with empty text, only when "
    "nothing in it can be read.";
sem read_notes.document = "The uploaded notes.";
sem read_notes.filename = "The file's name, a hint for the title.";
sem Reading.title = "A short title for the notes, from their content (at most 8 words).";
sem Reading.text = "The full transcription.";

def extract_concepts(title: str, notes: str, known: list[str]) -> list[NewConcept] by llm(
    max_tokens=16000, effort=Effort.LOW
);

sem extract_concepts = "Pull the key concepts a student must learn out of this note: terms, ideas, "
    "processes, laws, structures. Return EVERY key concept the note covers, between 3 and 25, most "
    "important first, INCLUDING concepts that already appear in `known`. For a concept that is the "
    "same as one in `known` (even if worded differently, singular or plural, or an abbreviation), "
    "still return it, but use exactly the known name so the app merges it instead of duplicating "
    "it. Base every definition only on what this note says. Never return two concepts that mean "
    "the same thing.";
sem extract_concepts.title = "The note's title.";
sem extract_concepts.notes = "The note's text.";
sem extract_concepts.known = "Names of concepts the course already has.";
sem NewConcept.name = "The concept's name, short (1 to 5 words), in Title Case unless it is a "
    "symbol or acronym.";
sem NewConcept.definition = "A short definition in one or two sentences, from the notes.";
sem NewConcept.difficulty = "How hard the concept is for a student meeting it: EASY, MEDIUM or "
    "HARD.";

def relate_concepts(
    new_concepts: list[ConceptBrief], course_concepts: list[ConceptBrief], notes: str
) -> list[FoundLink] by llm(max_tokens=12000, effort=Effort.LOW);

sem relate_concepts = "Find how concepts relate. Return links that involve at least one of "
    "`new_concepts`, between\n"
    "names that appear exactly in `course_concepts`. PREREQUISITE_OF: the source must be "
    "understood before the\n"
    "target. PART_OF: the source is a component or a kind of the target. RELATED_TO: closely "
    "connected otherwise.\n"
    "Only include links the notes or definitions support; give each concept at least one link "
    "where reasonable;\n"
    "never link a concept to itself; no duplicate pairs.";
sem relate_concepts.new_concepts = "Concepts just found in a note.";
sem relate_concepts.course_concepts = "Every concept of the course, the new ones included.";
sem relate_concepts.notes = "The note the new concepts come from.";
sem FoundLink.source = "Exact name of the source concept.";
sem FoundLink.target = "Exact name of the target concept.";

def suggest_links(concepts: list[ConceptBrief], existing: list[str]) -> list[SuggestedLink] by llm(
    max_tokens=12000, effort=Effort.LOW
);

sem suggest_links = "Suggest up to 8 links missing from a student's concept map: pairs of concepts "
    "that are\n"
    "clearly related by their definitions but have no link in `existing`. Use exact concept names, "
    "never link a\n"
    "concept to itself, and give a one-sentence reason for each. Return an empty list when nothing "
    "is missing.";
sem suggest_links.existing = "The links the map has, written 'source -relation-> target'.";
sem SuggestedLink.reason = "Why the link holds, in one short sentence.";

def write_questions(
    concepts: list[QuizConcept], multiple_choice: int, short_answer: int
) -> list[WrittenQuestion] by llm(max_tokens=16000, effort=Effort.LOW);

sem write_questions = "Write quiz questions for a student, one per concept, in the order given, "
    "based ONLY on\n"
    "the concept's definition and the excerpt from the student's own notes: nothing the notes do "
    "not support.\n"
    "Write exactly `multiple_choice` multiple-choice questions and `short_answer` short-answer "
    "questions, mixed\n"
    "through the quiz; give the harder short-answer questions to the concepts with the lowest "
    "mastery. Make\n"
    "questions test understanding, not just recall of the name, and never put the concept's name "
    "in a way that\n"
    "gives the answer away.";
sem write_questions.concepts = "The concepts to ask about, each with a definition and an excerpt "
    "of the notes.";
sem WrittenQuestion.concept = "Exact name of the concept the question is about.";
sem WrittenQuestion.prompt = "The question.";
sem WrittenQuestion.options = "For MULTIPLE_CHOICE, exactly 4 plausible options with one correct; "
    "for SHORT_ANSWER, an empty list.";
sem WrittenQuestion.correct_option = "For MULTIPLE_CHOICE, the index (0 to 3) of the correct "
    "option; -1 for SHORT_ANSWER.";
sem WrittenQuestion.reference_answer = "A model answer in one or two sentences, from the notes.";
sem WrittenQuestion.explanation = "Why the answer is right, in one or two sentences, from the "
    "notes.";

def grade_answer(
    question: str, reference_answer: str, concept: QuizConcept, answer: str
) -> Grade by llm(max_tokens=6000, effort=Effort.LOW);

sem grade_answer = "Grade a student's short answer against the reference answer and the student's "
    "own notes.\n"
    "Be fair: accept answers that are right in other words, and give partial credit. Score from 0 "
    "(wrong or\n"
    "empty) to 1 (complete and correct). In the feedback, speak to the student in one to three "
    "sentences: say\n"
    "what was right and what was missing or wrong.";
sem Grade.score = "From 0.0 to 1.0.";
sem Grade.correct = "True when the score is 0.6 or more.";

def tutor_answer(
    question: str, excerpts: list[Excerpt], concepts: list[ConceptBrief], recent: list[Turn]
) -> Iterator[ByEvent] by llm(max_tokens=8000, effort=Effort.LOW);

sem tutor_answer = "You are a friendly study tutor. Answer the student's question using ONLY the "
    "excerpts of\n"
    "their own notes and the concept definitions given. After each claim, cite the excerpt it (by "
    "its label only, never a concept name in brackets) comes from by its\n"
    "label in square brackets, such as [N1] or [N2][N3]. If the excerpts and concepts do not cover "
    "the question,\n"
    "say plainly that their notes do not cover it, and suggest what they could add; do not answer "
    "from general\n"
    "knowledge, and cite no label for anything the notes do not cover. Keep answers clear and "
    "concise, using short paragraphs or bullets. Use `recent` only to\n"
    "understand follow-up questions.";
sem tutor_answer.question = "What the student asks.";
sem tutor_answer.excerpts = "Excerpts of the student's notes, each with a label to cite.";
sem tutor_answer.concepts = "Concepts of the course, with definitions taken from the notes.";
sem tutor_answer.recent = "The latest turns of the conversation.";

def weekly_summary(course: str, stats: StudyStats) -> WeeklySummary by llm(
    max_tokens=8000, effort=Effort.LOW
);

sem weekly_summary = "Write a short, encouraging weekly study summary for a student, from their "
    "statistics for one\n"
    "course. Mastery is from 0 to 1 (below 0.4 weak, 0.4 to 0.75 learning, above 0.75 strong; 0 "
    "reviews means not\n"
    "yet quizzed).";
sem WeeklySummary.headline = "One or two sentences on how the week went.";
sem WeeklySummary.strong_areas = "Up to 4 concepts or topics the student is strong in.";
sem WeeklySummary.weak_areas = "Up to 4 concepts or topics that need work.";
sem WeeklySummary.next_steps = "Up to 4 concrete things to study next.";
