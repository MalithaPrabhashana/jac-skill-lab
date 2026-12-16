import from stdjac { ByEvent }

def transcribe(doc: File, filename: str) -> str by llm(max_tokens=16000);

sem transcribe = "Transcribe the student's lecture notes (a PDF, a photo of handwritten notes, or "
    "a photo of a whiteboard) into clean Markdown. Keep every piece of content: headings, "
    "definitions, lists, formulas (as plain text or LaTeX), and tables. Describe each diagram in "
    "one or two sentences in square brackets. Do not add facts, explanations or commentary that "
    "are not in the notes. If the file holds no readable notes, answer with an empty string.";
sem transcribe.doc = "The uploaded notes file.";
sem transcribe.filename = "The file's name, for context only.";

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

sem Difficulty.EASY = "A basic term or fact a beginner can learn in a minute.";
sem Difficulty.MEDIUM = "An idea that needs some understanding of other concepts.";
sem Difficulty.HARD = "A complex mechanism, derivation or abstract idea that takes real study.";

enum RelKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem RelKind.PREREQUISITE_OF = "The source must be understood before the target. Example: "
    "Glycolysis prerequisite_of Krebs Cycle.";
sem RelKind.PART_OF = "The source is a component, stage or sub-part of the target: the smaller "
    "thing points to the bigger thing. Example: Thylakoid part_of Chloroplast; Calvin Cycle "
    "part_of Photosynthesis. Never the other way round.";
sem RelKind.RELATED_TO = "The two are closely connected in the notes (one produces, uses, opposes "
    "or is an example of the other), but neither is a prerequisite or a part of the other. "
    "Example: ATP related_to Cellular Respiration.";

obj ExtractedConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        same_as: str;
}

sem ExtractedConcept.name = "The concept's short name, as the notes call it, in Title Case where "
    "natural (for example 'Calvin Cycle').";
sem ExtractedConcept.definition = "One or two sentences defining it, using only what the notes say.";
sem ExtractedConcept.difficulty = "How hard the concept is to learn.";
sem ExtractedConcept.same_as = "If this concept is the same as one of the existing concept names "
    "(a synonym, an abbreviation, a different spelling or the singular/plural), that existing name "
    "exactly as given; otherwise an empty string.";

obj ExtractedConcepts {
    has concepts: list[ExtractedConcept];
}

def extract_concepts(
    note_title: str, note_text: str, existing: list[str]
) -> ExtractedConcepts by llm(max_tokens=8000);

sem extract_concepts = "Read a student's lecture notes and list the key concepts they teach: "
    "terms, processes, structures, theories, laws, formulas and people that the notes explain. "
    "List every key concept the notes cover, including ones that already exist in the course (mark "
    "those with same_as) - do not leave a concept out because it already exists. Return between 3 "
    "and 25 concepts depending on how much the notes cover; skip trivial words and course "
    "logistics. Use only the notes: never add facts that are not in them.";
sem extract_concepts.note_title = "The title of the note.";
sem extract_concepts.note_text = "The text of the note.";
sem extract_concepts.existing = "Names of concepts already in this course, from earlier notes. "
    "When the notes cover one of them, still list it, with same_as set to that existing name.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj FoundLink {
    has source: str,
        target: str,
        kind: RelKind,
        reason: str;
}

sem FoundLink.source = "The exact name of the source concept, from the list given.";
sem FoundLink.target = "The exact name of the target concept, from the list given.";
sem FoundLink.kind = "How the source relates to the target.";
sem FoundLink.reason = "A short phrase saying why, based on the definitions or notes.";

obj FoundLinks {
    has links: list[FoundLink];
}

def find_links(concepts: list[ConceptBrief], focus: list[str]) -> FoundLinks by llm(
    model="gpt-4.1", max_tokens=6000
);

sem find_links = "Find how concepts from a student's course relate, as directed links source -> "
    "target. Read each kind's meaning and direction carefully: for part_of the smaller part is the "
    "source and the whole is the target; for prerequisite_of the concept learned first is the "
    "source. Only link concepts whose definitions show a real relationship. Each link must involve "
    "at least one concept named in focus. Use concept names exactly as given. Do not link a "
    "concept to itself. Return at most 40 links.";
sem find_links.concepts = "Every concept of the course, with its definition.";
sem find_links.focus = "The names of the concepts that were just added; find links for these.";

def suggest_missing(concepts: list[ConceptBrief], existing_links: list[str]) -> FoundLinks by llm(
    model="gpt-4.1", max_tokens=4000
);

sem suggest_missing = "A student's concept map may be missing links. Suggest up to 8 directed "
    "links (source -> target) between the given concepts that are clearly supported by the "
    "definitions but are not among the existing links in either direction. For part_of the smaller "
    "part is the source and the whole the target; for prerequisite_of the concept learned first is "
    "the source. Use concept names exactly as given. Return no links if none are clearly missing.";
sem suggest_missing.concepts = "Every concept of the course, with its definition.";
sem suggest_missing.existing_links = "The links that already exist, each written 'source -> target "
    "(kind)'.";

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

sem QuestionKind.MULTIPLE_CHOICE = "A question with exactly four answer choices, one of them "
    "correct.";
sem QuestionKind.SHORT_ANSWER = "A question the student answers in one to three sentences of their "
    "own.";

obj QuizSource {
    has concept: str,
        definition: str,
        excerpt: str,
        kind: QuestionKind;
}

sem QuizSource.excerpt = "The part of the student's own notes about this concept.";
sem QuizSource.kind = "The kind of question to write for this concept.";

obj DraftQuestion {
    has concept: str,
        kind: QuestionKind,
        prompt: str,
        choices: list[str],
        correct_index: int,
        expected_answer: str,
        explanation: str;
}

sem DraftQuestion.concept = "The concept's name exactly as given.";
sem DraftQuestion.prompt = "The question. It must be answerable from the excerpt alone.";
sem DraftQuestion.choices = "For a multiple-choice question exactly four short, plausible choices "
    "with one correct; for a short-answer question an empty list.";
sem DraftQuestion.correct_index = "For multiple choice the 0-based index of the correct choice; "
    "for short answer -1.";
sem DraftQuestion.expected_answer = "A model answer, in one to three sentences, taken from the "
    "notes.";
sem DraftQuestion.explanation = "One or two sentences explaining the correct answer, citing what "
    "the notes say.";

obj DraftQuiz {
    has questions: list[DraftQuestion];
}

def write_quiz(items: list[QuizSource]) -> DraftQuiz by llm(max_tokens=8000);

sem write_quiz = "Write one quiz question for each concept given, in the same order, of the kind "
    "each asks for. Base every question, choice and answer only on the excerpt from the student's "
    "own notes and the definition: never test facts the notes do not contain. Test understanding, "
    "not just recall of the name: ask what it does, why, where, or how it relates. Do not reveal "
    "the answer in the question. Vary which position holds the correct choice.";
sem write_quiz.items = "The concepts to ask about, each with the student's notes about it.";

obj Grade {
    has score: float,
        right_points: str,
        missing_points: str,
        feedback: str;
}

sem Grade.score = "From 0 to 1: 1 when the answer covers the expected answer's key points "
    "correctly, around 0.5 when it is partly right, 0 when it is wrong, empty or off topic.";
sem Grade.right_points = "What the student got right, in one sentence; empty if nothing.";
sem Grade.missing_points = "What was missing or wrong, in one sentence; empty if nothing.";
sem Grade.feedback = "One or two encouraging sentences to the student explaining the correct "
    "answer, based on the notes.";

def grade_answer(
    question: str, expected_answer: str, excerpt: str, student_answer: str
) -> Grade by llm(max_tokens=1500);

sem grade_answer = "Grade a student's short answer against the expected answer and their own "
    "notes. Judge meaning, not wording or spelling. Do not penalise extra correct detail. Use only "
    "the notes to decide what is correct.";
sem grade_answer.question = "The quiz question.";
sem grade_answer.expected_answer = "The model answer from the notes.";
sem grade_answer.excerpt = "The relevant part of the student's notes.";
sem grade_answer.student_answer = "What the student wrote.";

obj NoteChunk {
    has ref: int,
        note: str,
        text: str;
}

sem NoteChunk.ref = "The number of the note this excerpt comes from, used to cite it as [ref].";
sem NoteChunk.note = "The title of the note this excerpt comes from.";
sem NoteChunk.text = "An excerpt of the student's note.";

obj Turn {
    has role: str,
        text: str;
}

def tutor_reply(
    earlier_turns: list[Turn],
    notes: list[NoteChunk],
    concepts: list[ConceptBrief],
    current_question: str,
) -> Iterator[ByEvent] by llm(max_tokens=1600);

sem tutor_reply = "You are StudyGraph's friendly study tutor. Answer the student's "
    "current_question, and only that question, using ONLY the note excerpts and concepts given, "
    "which come from the student's own lecture notes; never use outside knowledge, even if you "
    "know the answer. earlier_turns are past conversation, already answered: use them only to "
    "understand what a follow-up question refers to, and never answer an earlier question again. "
    "Cite the note each statement comes from with the note's number in square brackets right after "
    "it, for example [1] or [2]; use only the numbers given in the excerpts' ref fields, and never "
    "cite anything else in brackets. If the excerpts do not contain the answer to "
    "current_question, say plainly that your notes don't cover this, mention what related topics "
    "the notes do cover if any, do not guess, and cite nothing. Keep answers clear and concise "
    "(usually under 200 words), use short paragraphs or bullet points, and explain in simple "
    "terms.";
sem tutor_reply.current_question = "The question the student is asking now: answer this one.";
sem tutor_reply.notes = "The most relevant excerpts from the student's notes, each with its note's "
    "number (ref) and title.";
sem tutor_reply.concepts = "Concepts from the student's course, with definitions taken from the "
    "notes.";
sem tutor_reply.earlier_turns = "Earlier turns of the conversation, oldest first, already answered.";

obj ConceptStat {
    has name: str,
        mastery: float,
        reviews: int,
        last_score: float;
}

obj WeekStats {
    has course: str,
        quizzes_this_week: int,
        average_score_this_week: float,
        study_streak_days: int,
        concepts: list[ConceptStat];
}

sem ConceptStat.mastery = "0 to 1. Below 0.4 is weak, 0.4 to 0.75 is learning, above 0.75 is "
    "strong.";
sem ConceptStat.reviews = "How many quizzes have covered this concept; 0 means never quizzed.";
sem ConceptStat.last_score = "The latest quiz score from 0 to 1, or -1 if never quizzed.";

obj WeeklyDraft {
    has overview: str,
        strong_areas: list[str],
        weak_areas: list[str],
        next_steps: list[str];
}

sem WeeklyDraft.overview = "Two or three encouraging sentences summarising the student's week.";
sem WeeklyDraft.strong_areas = "Up to 4 short points naming the concepts or topics the student is "
    "strong in; empty if none yet.";
sem WeeklyDraft.weak_areas = "Up to 4 short points naming the weakest concepts or topics.";
sem WeeklyDraft.next_steps = "3 to 5 concrete actions for the coming days, naming specific "
    "concepts to study or quiz.";

def write_weekly_summary(stats: WeekStats) -> WeeklyDraft by llm(max_tokens=1500);

sem write_weekly_summary = "Write a short weekly progress report for a student from their study "
    "statistics. Be specific (name concepts), honest and encouraging. If they have not taken "
    "quizzes yet, say so and suggest starting with a quiz. Base everything only on the statistics "
    "given.";
