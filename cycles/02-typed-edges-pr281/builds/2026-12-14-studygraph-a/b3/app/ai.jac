"""What the language model answers for StudyGraph: reading notes, concepts and links, quizzes and grading, and tutoring."""

import from stdjac { ByEvent, Message }

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

enum RelationKind {
    IS_PREREQUISITE_OF,
    IS_PART_OF,
    IS_RELATED_TO,
}

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

obj QuizConcept {
    has name: str,
        definition: str,
        difficulty: str,
        ask_as: QuestionKind,
        notes: str;
}

obj QuestionDraft {
    has concept: str,
        kind: QuestionKind,
        question: str,
        choices: list[str],
        correct_choice: int,
        model_answer: str,
        explanation: str;
}

obj QuizDraft {
    has questions: list[QuestionDraft];
}

obj Grade {
    has score: float,
        right: list[str],
        missing: list[str],
        feedback: str;
}

obj Source {
    has n: int,
        note: str,
        text: str;
}

obj ConceptStat {
    has name: str,
        mastery: float,
        reviews: int,
        last_score: float,
        due: str;
}

obj WeekStats {
    has course: str,
        quizzes_this_week: int,
        average_score_this_week: float,
        study_streak_days: int,
        concepts_due_now: int,
        concepts: list[ConceptStat];
}

obj Weekly {
    has headline: str,
        strong_areas: list[str],
        weak_areas: list[str],
        study_next: list[str];
}

obj Transcript {
    has text: str;
}

obj ConceptDraft {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        same_as: str;
}

obj Extraction {
    has concepts: list[ConceptDraft];
}

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj RelationDraft {
    has first: str,
        relation: RelationKind,
        second: str,
        reason: str;
}

obj Relations {
    has links: list[RelationDraft];
}

sem Difficulty.EASY = "A basic fact or term a beginner learns first.";
sem Difficulty.MEDIUM = "Needs some understanding of other concepts.";
sem Difficulty.HARD = "Abstract, multi-step or easily confused; needs real study.";
sem RelationKind.IS_PREREQUISITE_OF = "'<first> is a prerequisite of <second>': a student must "
    "understand the first before they can understand the second. Example: 'Glycolysis' "
    "IS_PREREQUISITE_OF 'Krebs Cycle'.";
sem RelationKind.IS_PART_OF = "'<first> is part of <second>': the first is a component, stage, "
    "structure inside, or sub-topic of the second, which is the bigger whole. Example: 'Calvin "
    "Cycle' IS_PART_OF 'Photosynthesis', 'Nucleus' IS_PART_OF 'Eukaryotic Cell'. Never the other "
    "way round.";
sem RelationKind.IS_RELATED_TO = "'<first> is related to <second>': closely connected in the notes "
    "(contrast, cause and effect, input and output, used together) when neither is a prerequisite "
    "or a part of the other.";

sem Transcript.text = "Everything the document says, in reading order, as plain text. Keep "
    "headings as Markdown headings, lists as lists and formulas as plain ASCII text (write arrows "
    "as -> and subscripts inline, like CO2), never LaTeX or escape codes. For handwriting or a "
    "whiteboard photo, transcribe what is written as faithfully as you can, and mark words you "
    "cannot read as [illegible]. Describe diagrams briefly in square brackets. Do not summarise "
    "and do not add anything that is not in the document.";

sem ConceptDraft.name = "The concept's name: a short noun phrase as the notes write it, e.g. "
    "'Calvin Cycle' or 'Phospholipid Bilayer'. No numbering, no trailing punctuation.";
sem ConceptDraft.definition = "One or two plain sentences that define the concept, using only what "
    "the notes say about it.";
sem ConceptDraft.difficulty = "How hard the concept is for a student meeting it in these notes.";
sem ConceptDraft.same_as = "If this concept is the same thing as one of the known concepts (a "
    "synonym, an abbreviation or another spelling), that known concept's exact name. Otherwise an "
    "empty string.";
sem Extraction.concepts = "The key concepts of the notes: the terms, processes, structures, laws, "
    "people or ideas a student must know. Usually 4 to 15, never trivial words or the course's "
    "name.";

sem RelationDraft = "One link, read as the sentence '<first> <relation> <second>'. Check the "
    "sentence is true before giving it.";
sem RelationDraft.first = "The exact name of the first concept of the sentence, from the list "
    "given.";
sem RelationDraft.second = "The exact name of the second concept of the sentence, from the list "
    "given.";
sem RelationDraft.reason = "A short phrase from the notes that justifies the link.";

def transcribe(document: File, title: str) -> Transcript by llm(
    max_tokens=32000, max_output_retries=1
);

def extract_concepts(title: str, text: str, known: list[str]) -> Extraction by llm(
    max_tokens=8000, max_output_retries=2
);

def find_relations(
    concepts: list[ConceptBrief], focus: list[str], existing: list[str], text: str
) -> Relations by llm(model="gpt-4.1", max_tokens=8000, max_output_retries=2);

def suggest_links(concepts: list[ConceptBrief], existing: list[str]) -> Relations by llm(
    model="gpt-4.1", max_tokens=6000, max_output_retries=2
);

def write_quiz(concepts: list[QuizConcept]) -> QuizDraft by llm(
    max_tokens=10000, max_output_retries=2
);

def grade_answer(question: str, model_answer: str, notes: str, student_answer: str) -> Grade by llm(
    model="gpt-4.1", max_tokens=1500, max_output_retries=2
);

def tutor_reply(
    question: str, sources: list[Source], concepts: list[ConceptBrief], history: list[Message]
) -> Iterator[ByEvent] by llm(conversation=history, max_tokens=1800);

def weekly_report(stats: WeekStats) -> Weekly by llm(max_tokens=2000, max_output_retries=2);

def difficulty_text(d: Difficulty) -> str;
def kind_text(k: RelationKind) -> str;

sem transcribe = "Read a student's lecture notes (a PDF, a photo of handwritten notes, or a photo "
    "of a whiteboard) and transcribe all of their text.";
sem transcribe.document = "The file the student uploaded.";
sem transcribe.title = "The title the student gave the notes.";

sem extract_concepts = "Pull the key concepts out of a part of a student's lecture notes, each "
    "with a name, a short definition grounded in the notes, and a difficulty. Use only what the "
    "notes say. When a concept matches one already known for the course, say so in same_as instead "
    "of inventing a new name. Return every key concept these notes teach, including ones already "
    "known (mark those with same_as), so the course records that these notes cover them too.";
sem extract_concepts.title = "The title of the notes.";
sem extract_concepts.text = "The text of the notes, or one part of it.";
sem extract_concepts.known = "The names of concepts already known for this course.";

sem find_relations = "Find how the course's concepts relate, as links that each read as a true "
    "sentence: '<first> is a prerequisite of <second>', '<first> is part of <second>', or '<first> "
    "is related to <second>'. Only link concepts whose connection the notes support. Prefer links "
    "that involve the focus concepts. Do not repeat existing links. Every first and second must be "
    "a name from the concept list, and a concept is never linked to itself.";
sem find_relations.concepts = "Every concept of the course, with its definition.";
sem find_relations.focus = "The concepts just added, which most need links.";
sem find_relations.existing = "Links that already exist, as 'first -> kind -> second'.";
sem find_relations.text = "The notes the focus concepts came from, for evidence.";

sem suggest_links = "Suggest links that are missing from a student's concept map: pairs of "
    "concepts that are clearly connected (prerequisite of, part of, or related to) but not yet "
    "linked. Suggest at most 8, the most useful first, each with a short reason. Never suggest an "
    "existing link or a link of a concept to itself. Every first and second must be a name from "
    "the concept list.";
sem suggest_links.concepts = "Every concept of the course, with its definition.";
sem suggest_links.existing = "Links that already exist, as 'first -> kind -> second'.";

sem QuestionKind.MULTIPLE_CHOICE = "A question with exactly four answer choices, one of them "
    "correct.";
sem QuestionKind.SHORT_ANSWER = "A question the student answers in one to three sentences of their "
    "own.";
sem QuizConcept.ask_as = "The kind of question to write for this concept.";
sem QuizConcept.notes = "What the student's notes say about the concept: the only source a "
    "question may draw on.";
sem QuestionDraft.concept = "The exact name of the concept the question tests.";
sem QuestionDraft.kind = "The kind asked for in the concept's ask_as.";
sem QuestionDraft.question = "The question, clear and self-contained, testing understanding rather "
    "than recall of wording.";
sem QuestionDraft.choices = "For a multiple-choice question, exactly four plausible choices, "
    "without letters or numbers in front. For a short-answer question, an empty list.";
sem QuestionDraft.correct_choice = "For a multiple-choice question, the position (0 to 3) of the "
    "correct choice; vary the position across questions. For a short-answer question, -1.";
sem QuestionDraft.model_answer = "The ideal answer, in one to three sentences, taken from the "
    "notes.";
sem QuestionDraft.explanation = "Why the correct answer is right (and, for multiple choice, why "
    "the others are wrong), in one or two sentences grounded in the notes.";
sem Grade.score = "How correct and complete the student's answer is, from 0.0 (wrong or empty) to "
    "1.0 (fully correct). Give partial credit for partly right answers.";
sem Grade.right = "What the student got right, as short points. Empty if nothing.";
sem Grade.missing = "What is wrong or missing compared with the model answer, as short points. "
    "Empty if nothing.";
sem Grade.feedback = "One or two encouraging sentences that explain the grade to the student.";

sem write_quiz = "Write one quiz question for each concept, in the same order as given, based only "
    "on the student's notes for that concept. Use the kind of question each concept asks for. "
    "Never test facts that are not in the notes.";
sem write_quiz.concepts = "The concepts to quiz, weakest first.";
sem grade_answer = "Grade a student's short answer against the model answer and the notes. Judge "
    "meaning, not wording, spelling or grammar. Be fair and encouraging, and base the judgement "
    "only on the notes.";
sem grade_answer.question = "The question that was asked.";
sem grade_answer.model_answer = "The ideal answer.";
sem grade_answer.notes = "What the student's notes say on the topic.";
sem grade_answer.student_answer = "What the student wrote.";

sem Source.n = "The source's number, which an answer cites as [n].";
sem Source.note = "The title of the note the passage comes from.";
sem Source.text = "A passage of the student's own notes.";

sem tutor_reply = "You are StudyGraph's tutor. Answer the student's question using ONLY the "
    "numbered passages from their own notes and the concept list; never use outside knowledge, "
    "even if you know the answer. After each sentence that uses a passage, cite it as [n] with the "
    "passage's number. Explain clearly and simply, in short paragraphs or a short list, and keep "
    "it under about 200 words. If the notes do not contain what is needed to answer, begin your "
    "reply with exactly NOT_IN_NOTES: and then say in one or two sentences that their notes do not "
    "cover this, mention what the notes do cover that is closest, and suggest uploading notes on "
    "the topic. Do not guess.";
sem tutor_reply.question = "What the student asked now.";
sem tutor_reply.sources = "Passages from the student's notes that may answer the question, "
    "numbered.";
sem tutor_reply.concepts = "The key concepts of the course, with definitions taken from the notes.";

sem ConceptStat.mastery = "From 0.0 (weak) to 1.0 (strong).";
sem ConceptStat.reviews = "How many times it has been quizzed; 0 means never.";
sem ConceptStat.last_score = "Its latest quiz score from 0.0 to 1.0, or -1 if never quizzed.";
sem ConceptStat.due = "The date of its next review; empty means due now.";
sem Weekly.headline = "One encouraging sentence that sums up the student's week in this course.";
sem Weekly.strong_areas = "Up to four concepts the student is strong in (mastery 0.6 or more), "
    "each with a few words of why. Leave it empty when no concept reaches 0.6; never invent "
    "strengths.";
sem Weekly.weak_areas = "Two to four concepts or topics the student is weak in, each with a few "
    "words of why.";
sem Weekly.study_next = "Three to five concrete next steps, most important first, naming concepts "
    "(for example 'Quiz yourself on X, then review how it links to Y').";
sem weekly_report = "Write a short, friendly weekly study summary for a student from their "
    "progress numbers in one course. Base every statement on the numbers given, and name real "
    "concepts from the list.";
