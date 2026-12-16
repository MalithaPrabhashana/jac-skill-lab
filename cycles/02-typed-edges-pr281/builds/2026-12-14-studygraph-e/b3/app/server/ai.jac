"""What the language model is asked: reading notes, finding concepts and links, quizzes, grading, tutoring, summaries."""

import from stdjac { ByError, ByEvent }

def read_document(title: str, doc: File) -> Iterator[ByEvent] by llm(max_tokens=16000);

sem read_document = "Transcribe the student's lecture notes into clean Markdown text. Keep every "
    "fact, definition, formula, example, list and heading, in the order they appear; write tables "
    "as Markdown tables and describe each diagram or figure in one line as [Figure: ...]. Do not "
    "add anything the document does not say, do not summarize, and do not comment. Answer with the "
    "transcription only.";
sem read_document.title = "The name the student gave the notes.";
sem read_document.doc = "The notes: a PDF, or a photo of handwritten notes or a whiteboard.";

def friendly_error(e: ByError) -> str;

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic term or fact a beginner learns first.";
sem Difficulty.MEDIUM = "An idea that needs some understanding of other concepts.";
sem Difficulty.HARD = "A complex mechanism, process or idea that builds on several others.";

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty;
}

sem FoundConcept.name = "The concept's short name, 1 to 5 words, as the notes call it (e.g. "
    "'Osmosis', 'Krebs Cycle').";
sem FoundConcept.definition = "One or two plain sentences defining it, using only what the notes "
    "say.";
sem FoundConcept.difficulty = "How hard the concept is for a student new to the subject.";

obj Extraction {
    has concepts: list[FoundConcept];
}

sem Extraction.concepts = "The key concepts, most important first, with no duplicates.";

def extract_concepts(title: str, part: str) -> Extraction by llm(
    max_tokens=8000, max_output_retries=2
);

sem extract_concepts = "Find the key concepts a student must learn from this part of their lecture "
    "notes: the terms, processes, structures, laws and ideas worth being quizzed on. Take between "
    "3 and 15 depending on how much the part covers. Skip trivia, page furniture and the lecture's "
    "title. Use only what the notes say.";
sem extract_concepts.title = "The notes' title.";
sem extract_concepts.part = "The text of one part of the notes.";

obj Match {
    has name: str,
        same_as: str;
}

sem Match.name = "One of the found names, exactly as given.";
sem Match.same_as = "The known name it means, exactly as given, or an empty string when it is a "
    "different concept.";

obj Matches {
    has matches: list[Match];
}

def match_duplicates(found: list[Brief], known: list[Brief]) -> Matches by llm(
    max_tokens=4000, max_output_retries=2
);

sem match_duplicates = "A student's course already has the known concepts, and new notes gave the "
    "found ones. For each found name, say which known concept it is the same concept as: a "
    "synonym, an abbreviation or symbol (e.g. 'Na+/K+ pump' and 'Sodium-potassium pump'), a "
    "singular or plural, or a different wording of the same idea. Concepts that are only related, "
    "or where one is a kind or part of the other (e.g. 'Simple diffusion' and 'Diffusion'), are "
    "different. Answer one match for every found name.";
sem match_duplicates.found = "Concepts from the new notes, with their definitions.";
sem match_duplicates.known = "Concepts the course already has, with their definitions. Two "
    "concepts are the same only when their definitions describe the same thing.";

enum LinkKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem LinkKind.PREREQUISITE_OF = "The source must be understood before the target can be.";
sem LinkKind.PART_OF = "The source is a component, stage, step or kind of the target.";
sem LinkKind.RELATED_TO = "The two are closely connected in another way (contrast, cause, same "
    "topic).";

obj Brief {
    has name: str,
        definition: str;
}

obj FoundLink {
    has source: str,
        target: str,
        kind: LinkKind,
        why: str;
}

sem FoundLink.source = "A concept name, exactly as listed. The link reads as a sentence: source "
    "kind target, e.g. Glycolysis prerequisite_of Krebs cycle, Ribosome part_of Cell.";
sem FoundLink.target = "Another concept name, exactly as listed.";
sem FoundLink.why = "A short reason, under 15 words.";

obj FoundLinks {
    has links: list[FoundLink];
}

def find_links(notes: str, concepts: list[Brief], focus: list[str]) -> FoundLinks by llm(
    max_tokens=6000, max_output_retries=2
);

sem find_links = "Link the concepts of a student's course into a knowledge graph, using the notes "
    "as evidence. Every link joins two different concepts from the list, and at least one of them "
    "is in focus. Give each focus concept one to three links where the notes support them, "
    "preferring prerequisite_of and part_of where they fit. Use the concept names exactly as "
    "listed.";
sem find_links.notes = "The lecture notes the focus concepts came from.";
sem find_links.concepts = "Every concept of the course.";
sem find_links.focus = "The concepts found in these notes.";

def suggest_links(concepts: list[Brief], existing: list[str]) -> FoundLinks by llm(
    max_tokens=4000, max_output_retries=2
);

sem suggest_links = "Suggest up to 8 links that are missing from a student's concept map and would "
    "most help them see how the ideas fit together. Only join concepts from the list, by their "
    "exact names, and never repeat an existing link in either direction.";
sem suggest_links.concepts = "The concepts of the course with their definitions.";
sem suggest_links.existing = "The links the map already has, as 'source -> target'.";

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

obj StudyConcept {
    has name: str,
        definition: str,
        difficulty: str,
        mastery: float,
        excerpt: str;
}

sem StudyConcept.mastery = "How well the student knows it, 0 to 1.";
sem StudyConcept.excerpt = "What the student's own notes say about it.";

obj DraftQuestion {
    has concept: str,
        kind: QuestionKind,
        prompt: str,
        options: list[str],
        answer_index: int,
        ideal_answer: str,
        explanation: str;
}

sem DraftQuestion.concept = "The name of the concept it tests, exactly as given.";
sem DraftQuestion.prompt = "The question, self-contained and clear.";
sem DraftQuestion.options = "For multiple choice: exactly 4 options, one correct and three "
    "plausible but wrong. For short answer: empty.";
sem DraftQuestion.answer_index = "For multiple choice: the index (0 to 3) of the correct option. "
    "For short answer: -1.";
sem DraftQuestion.ideal_answer = "The model answer in 1 to 3 sentences, taken from the notes.";
sem DraftQuestion.explanation = "Why the answer is right, in 1 or 2 sentences, based on the notes.";

obj QuizDraft {
    has questions: list[DraftQuestion];
}

def write_quiz(concepts: list[StudyConcept]) -> QuizDraft by llm(
    max_tokens=9000, max_output_retries=2
);

sem write_quiz = "Write a quiz for a student: exactly one question for each concept given, in the "
    "same order. Mix the kinds: about 6 in 10 multiple choice and the rest short answer, giving "
    "short answer to concepts the student knows better or that are harder. Every question, option "
    "and answer must be based only on the excerpts and definitions from the student's own notes, "
    "never on outside knowledge. Test understanding, not word matching, and never reveal the "
    "answer in the question.";
sem write_quiz.concepts = "The concepts to test, weakest first, each with what the notes say about "
    "it.";

obj Grade {
    has score: float,
        feedback: str;
}

sem Grade.score = "From 0 to 1: 1 for a correct and complete answer, about 0.5 for a partly "
    "correct one, 0 for a wrong or empty one.";
sem Grade.feedback = "Two or three sentences to the student: what they got right, and what was "
    "missing or wrong.";

def grade_answer(
    concept: str, question: str, ideal_answer: str, notes: str, answer: str
) -> Grade by llm(max_tokens=1200, max_output_retries=2);

sem grade_answer = "Grade a student's short answer to a quiz question, against the model answer "
    "and their own notes. Accept any wording that shows the same understanding; do not demand the "
    "exact words.";
sem grade_answer.notes = "What the student's notes say about the concept.";
sem grade_answer.answer = "The student's answer.";

def tutor_reply(
    question: str, course: str, sources: str, concepts: str, earlier: str
) -> Iterator[ByEvent] by llm(max_tokens=1800);

sem tutor_reply = "You are a friendly study tutor. Answer the student's question using only the "
    "passages from their own notes, never outside knowledge. After each fact you use, cite the "
    "passage it came from as [S1], [S2] and so on. Explain simply, in short paragraphs or a short "
    "list, and use **bold** for key terms. If the passages do not contain the answer, say plainly "
    "that their notes don't cover it, name what the notes do cover that is closest, and suggest "
    "adding notes on the topic; do not answer it from general knowledge. Earlier turns of the "
    "conversation are given so follow-up questions make sense.";
sem tutor_reply.earlier = "The conversation so far, oldest first.";
sem tutor_reply.question = "The student's question.";
sem tutor_reply.course = "The course's name.";
sem tutor_reply.sources = "Passages from the student's notes, each headed by its label [S1], "
    "[S2]... and the note it is from.";
sem tutor_reply.concepts = "Concepts found in the student's notes, with their definitions.";

obj Summary {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem Summary.overview = "Two or three encouraging sentences on how the week went, with numbers.";
sem Summary.strong = "Up to 4 strong areas: concept or topic names, each with a few words on why.";
sem Summary.weak = "Up to 4 weak areas: concept or topic names, each with a few words on why.";
sem Summary.next_steps = "Three to five concrete things to study next, most important first.";

def weekly_summary(course: str, stats: str) -> Summary by llm(
    max_tokens=1500, max_output_retries=2
);

sem weekly_summary = "Write a student's weekly study summary for one course from their study data: "
    "strong areas, weak areas and what to study next. Base it only on the data given; if there was "
    "little activity, say so kindly and suggest how to start. Address the student as 'you'.";
sem weekly_summary.stats = "This week's study data: quiz results, mastery of each concept and what "
    "is due.";
