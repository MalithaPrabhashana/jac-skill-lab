"""What StudyGraph asks the language model: reading notes, finding concepts, quizzing, tutoring and summing up."""

import from stdjac { ByEvent }

obj NoteReading {
    has title: str,
        text: str;
}

sem NoteReading.title = "A short, descriptive title for the notes, at most eight words.";
sem NoteReading.text = "Everything the document says, transcribed faithfully as plain text with "
    "simple Markdown headings and bullet lists. Keep formulas, definitions and examples. For "
    "handwriting or a whiteboard, transcribe what is written and describe diagrams in one or two "
    "sentences. Never add facts that are not there.";

def read_document(document: File, filename: str) -> NoteReading by llm(max_tokens=16000);

sem read_document = "Read a student's lecture notes (a PDF, or a photo of handwritten notes or a "
    "whiteboard) and transcribe them into clean study text.";
sem read_document.document = "The uploaded notes.";
sem read_document.filename = "The name the file was uploaded with, a hint for the title.";

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic fact or term a beginner learns first.";
sem Difficulty.MEDIUM = "An idea that needs some understanding of other concepts.";
sem Difficulty.HARD = "A complex mechanism, derivation or idea that builds on several others.";

enum LinkKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem LinkKind.PREREQUISITE_OF = "source must be understood before target, e.g. source 'ATP' is a "
    "prerequisite of target 'Cellular Respiration'.";
sem LinkKind.PART_OF = "source is a component, stage or sub-topic of target, e.g. source 'Nucleus' "
    "is part of target 'Eukaryotic Cell'; never the other way round.";
sem LinkKind.RELATED_TO = "The two are closely connected, compared or contrasted, with no order "
    "between them.";

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty;
}

sem FoundConcept.name = "The concept's name as a short noun phrase in Title Case, e.g. 'Calvin "
    "Cycle'. If it is the same concept as one of the known concepts, use the known name exactly.";
sem FoundConcept.definition = "One or two sentences defining the concept, using only what the "
    "notes say.";
sem FoundConcept.difficulty = "How hard the concept is for a student.";

obj FoundLink {
    has source: str,
        target: str,
        kind: LinkKind;
}

sem FoundLink.source = "The name of the concept the link starts from, exactly as written in the "
    "concepts or known concepts.";
sem FoundLink.target = "The name of the concept the link points to, exactly as written in the "
    "concepts or known concepts.";

obj Extraction {
    has concepts: list[FoundConcept],
        links: list[FoundLink];
}

sem Extraction.concepts = "The key concepts these notes teach: between 3 and 25, the ideas a "
    "student must know, not every passing word. Also include every known concept these notes "
    "explain or use in a meaningful way, under its exact known name, so the notes are linked to "
    "it.";
sem Extraction.links = "How the concepts relate, among the new concepts and between new and known "
    "concepts. Only links the notes support.";

def extract_concepts(
    note_title: str, note_text: str, known_concepts: list[str]
) -> Extraction by llm(max_tokens=8000, max_output_retries=2);

sem extract_concepts = "Pull the key concepts out of a student's lecture notes for a study "
    "knowledge graph, and find how they relate. Reuse a known concept's exact name when the notes "
    "talk about the same idea, so concepts are merged instead of duplicated.";
sem extract_concepts.note_title = "The title of the notes.";
sem extract_concepts.note_text = "The notes themselves.";
sem extract_concepts.known_concepts = "Concepts already in this course, from other notes.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj LinkIdea {
    has source: str,
        target: str,
        kind: LinkKind,
        reason: str;
}

sem LinkIdea.source = "The exact name of one of the given concepts.";
sem LinkIdea.target = "The exact name of another of the given concepts.";
sem LinkIdea.reason = "One short sentence saying why the link holds.";

def suggest_links(
    concepts: list[ConceptBrief], existing_links: list[FoundLink]
) -> list[LinkIdea] by llm(max_tokens=4000, max_output_retries=2);

sem suggest_links = "A student's knowledge graph is missing links. Suggest up to 8 useful links "
    "between the given concepts that are not already linked, judged from their definitions. Never "
    "repeat an existing link and never link a concept to itself.";
sem suggest_links.concepts = "Every concept in the course, with its definition.";
sem suggest_links.existing_links = "The links the graph has already.";

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

sem QuestionKind.MULTIPLE_CHOICE = "Four options, exactly one correct.";
sem QuestionKind.SHORT_ANSWER = "The student writes one to three sentences.";

obj StudyConcept {
    has name: str,
        definition: str,
        excerpts: list[str];
}

sem StudyConcept.excerpts = "Passages from the student's own notes about this concept: the only "
    "source of truth.";

obj DraftQuestion {
    has concept: str,
        kind: QuestionKind,
        question: str,
        choices: list[str],
        correct_choice: int,
        model_answer: str,
        explanation: str;
}

sem DraftQuestion.concept = "The exact name of the concept the question tests.";
sem DraftQuestion.question = "The question, clear and self-contained, answerable from the excerpts "
    "alone.";
sem DraftQuestion.choices = "For multiple choice: exactly four short, plausible options. For short "
    "answer: an empty list.";
sem DraftQuestion.correct_choice = "For multiple choice: the 0-based index of the correct option. "
    "For short answer: -1.";
sem DraftQuestion.model_answer = "The ideal answer in one to three sentences, taken from the "
    "excerpts.";
sem DraftQuestion.explanation = "One or two sentences explaining why the answer is right, citing "
    "the notes.";

def write_quiz(concepts: list[StudyConcept], short_answers: int) -> list[DraftQuestion] by llm(
    max_tokens=7000, max_output_retries=2
);

sem write_quiz = "Write a quiz for a student: exactly one question per given concept, in the given "
    "order. Use only what the excerpts from the student's notes say; never test outside knowledge. "
    "Mix question kinds: write about the given number of short-answer questions and make the rest "
    "multiple choice. Test understanding, not just recall of wording.";
sem write_quiz.concepts = "The concepts to test, each with passages from the student's notes.";
sem write_quiz.short_answers = "How many of the questions should be short answer.";

obj Grade {
    has score: float,
        right: str,
        missing: str,
        feedback: str;
}

sem Grade.score = "From 0 to 1: 1 is fully correct and complete, 0.5 is partly right, 0 is wrong "
    "or blank.";
sem Grade.right = "What the student got right, in one sentence; empty if nothing.";
sem Grade.missing = "What was missing or wrong, in one sentence; empty if nothing.";
sem Grade.feedback = "Two or three encouraging sentences to the student explaining the score.";

def grade_answer(
    question: str, model_answer: str, student_answer: str, notes: list[str]
) -> Grade by llm(max_tokens=800, max_output_retries=2);

sem grade_answer = "Grade a student's short answer fairly against the model answer and their "
    "notes. Accept different wording that means the same thing. Do not reward answers that "
    "contradict the notes.";
sem grade_answer.notes = "Passages from the student's notes that the question is based on.";

obj Passage {
    has note: str,
        text: str;
}

sem Passage.note = "The exact title of the note the passage comes from.";

obj Turn {
    has role: str,
        text: str;
}

def tutor_reply(
    question: str,
    passages: list[Passage],
    note_titles: list[str],
    concepts: list[str],
    recent: list[Turn],
) -> Iterator[ByEvent] by llm(
    max_tokens=1800,
    system_prompt="You are StudyGraph's tutor. You answer a student's questions using ONLY the "
        "passages from their own lecture notes that you are given. Never use outside knowledge, "
        "even if you know the answer. After each fact, cite the note it came from by writing that "
        "passage's note title exactly as given, in square brackets, for example [cells]; never "
        "invent other titles and never cite headings. Answer only the current question: earlier "
        "turns are there only to understand follow-ups. If the passages do not contain the answer, "
        "say clearly that their notes do not cover it, do not guess and cite nothing, and suggest "
        "what notes they could upload. Be clear and encouraging; use short paragraphs or bullet "
        "lists.",
);

sem tutor_reply = "Answer the student's question from their notes, citing each note used.";
sem tutor_reply.question = "What the student asks now.";
sem tutor_reply.passages = "The passages of the student's notes that may answer the question: the "
    "only source allowed.";
sem tutor_reply.note_titles = "The exact titles of the student's notes: the only things that may "
    "be cited.";
sem tutor_reply.concepts = "The concepts in the student's course, for context.";
sem tutor_reply.recent = "The last turns of the conversation, oldest first, for follow-up "
    "questions.";

obj ConceptRecord {
    has name: str,
        difficulty: str,
        mastery: float,
        reviews: int,
        last_score: float;
}

sem ConceptRecord.mastery = "0 to 1; meaningless when reviews is 0 (never quizzed).";

obj WeekFacts {
    has course: str,
        quizzes_this_week: int,
        average_score_this_week: float,
        study_days_this_week: int,
        streak_days: int,
        tutor_questions_this_week: int;
}

obj WeeklySummary {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem WeeklySummary.overview = "Two or three warm, honest sentences on how the student's week went "
    "in this course.";
sem WeeklySummary.strong = "Up to five concept names (exactly as given) the student has mastered "
    "or is doing well on.";
sem WeeklySummary.weak = "Up to five concept names (exactly as given) that are weak or never "
    "quizzed and need work.";
sem WeeklySummary.next_steps = "Three to five concrete things to study or do next, each one short "
    "sentence, naming concepts.";

def weekly_summary(facts: WeekFacts, concepts: list[ConceptRecord]) -> WeeklySummary by llm(
    max_tokens=1500, max_output_retries=2
);

sem weekly_summary = "Write the student's weekly study summary for one course from their quiz "
    "results and mastery of each concept. Only name concepts from the list. If nothing has been "
    "quizzed yet, say so kindly and suggest starting with the hardest or most central concepts.";
