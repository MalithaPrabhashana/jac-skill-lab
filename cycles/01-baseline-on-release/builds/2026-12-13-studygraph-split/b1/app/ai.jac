import from stdjac { ByError, ByEvent }

obj Transcript {
    has text: str,
        readable: bool = True;
}

sem Transcript.text = "Everything written in the document, as plain text with line breaks. Keep "
    "headings, lists, formulas and labels of diagrams. Describe each diagram or drawing in one "
    "short bracketed line, such as [Diagram: the cell membrane with channels].";
sem Transcript.readable = "False only when the document holds no readable study material at all.";

def transcribe(document: File, title: str) -> Transcript by llm(max_tokens=16000);

sem transcribe = "Read a student's lecture notes: a PDF, a photo of handwritten notes or a photo "
    "of a whiteboard. Transcribe all of the text faithfully, in reading order. Do not summarise, "
    "do not add facts that are not in the document.";
sem transcribe.document = "The notes to read.";
sem transcribe.title = "The name the student gave these notes.";

obj ExtractedConcept {
    has name: str,
        definition: str,
        difficulty: str;
}

sem ExtractedConcept.name = "The concept's name, short and in Title Case as a textbook would name "
    "it (e.g. 'Krebs Cycle'). Reuse the exact name from known_concepts when the notes talk about "
    "one of those.";
sem ExtractedConcept.definition = "A one or two sentence definition written only from what the "
    "notes say.";
sem ExtractedConcept.difficulty = "How hard the concept is for a student: exactly one of easy, "
    "medium, hard.";

obj ConceptBatch {
    has concepts: list[ExtractedConcept];
}

sem ConceptBatch.concepts = "The key concepts of the notes, most important first: usually 5 to 20. "
    "No duplicates, no trivial words.";

def extract_concepts(note_title: str, text: str, known_concepts: list[str]) -> ConceptBatch by llm(
    max_tokens=6000
);

sem extract_concepts = "Pull the key study concepts out of a student's lecture notes. Use only "
    "what the notes say.";
sem extract_concepts.note_title = "The title of the notes.";
sem extract_concepts.text = "The notes, or one part of them.";
sem extract_concepts.known_concepts = "Concepts already in this course. When the notes cover one "
    "of them, use exactly that name so the two are merged.";

obj FoundLink {
    has source: str,
        target: str,
        relation: str;
}

sem FoundLink.source = "A concept name, exactly as given in concepts.";
sem FoundLink.target = "Another concept name, exactly as given in concepts.";
sem FoundLink.relation = "Exactly one of: 'prerequisite of' (source must be understood before "
    "target), 'part of' (source is a component or stage of target), 'related to' (closely "
    "connected otherwise).";

obj LinkBatch {
    has links: list[FoundLink];
}

def find_links(concepts: list[str], text: str) -> LinkBatch by llm(max_tokens=4000);

sem find_links = "Find how the concepts relate, using the notes as evidence. Give only links the "
    "notes support; prefer 'prerequisite of' and 'part of' where they fit. Each concept should "
    "have at least one link when the notes allow.";
sem find_links.concepts = "The concept names to link.";
sem find_links.text = "The student's notes.";

obj ConceptBrief {
    has name: str,
        definition: str;
}

obj SuggestedLink {
    has source: str,
        target: str,
        relation: str,
        reason: str;
}

sem SuggestedLink.source = "A concept name, exactly as given.";
sem SuggestedLink.target = "Another concept name, exactly as given.";
sem SuggestedLink.relation = "Exactly one of: 'prerequisite of', 'part of', 'related to'.";
sem SuggestedLink.reason = "One short sentence saying why, based on the definitions.";

obj SuggestionBatch {
    has links: list[SuggestedLink];
}

def suggest_links(
    concepts: list[ConceptBrief], existing_links: list[str]
) -> SuggestionBatch by llm(max_tokens=3000);

sem suggest_links = "A student's concept map is missing links. Suggest up to 8 useful links "
    "between concepts that are not linked yet, especially concepts with few or no links. Never "
    "repeat an existing link.";
sem suggest_links.concepts = "Every concept of the course with its definition.";
sem suggest_links.existing_links = "Links already in the map, as 'A -> relation -> B'.";

obj QuizSeed {
    has concept: str,
        definition: str,
        kind: str,
        excerpt: str;
}

obj DraftQuestion {
    has concept: str,
        kind: str,
        prompt: str,
        choices: list[str],
        answer_index: int,
        expected_answer: str,
        explanation: str;
}

sem DraftQuestion.concept = "The concept this question tests, exactly as given in the seed.";
sem DraftQuestion.kind = "The seed's kind: 'multiple_choice' or 'short_answer'.";
sem DraftQuestion.prompt = "The question. It must be answerable from the seed's excerpt alone, and "
    "must not give the answer away.";
sem DraftQuestion.choices = "For multiple_choice: exactly 4 short, plausible options, one of them "
    "correct. For short_answer: an empty list.";
sem DraftQuestion.answer_index = "For multiple_choice: the 0-based index of the correct option. "
    "For short_answer: -1.";
sem DraftQuestion.expected_answer = "A model answer in one to three sentences, taken from the "
    "notes.";
sem DraftQuestion.explanation = "One or two sentences explaining why the answer is right, citing "
    "the notes.";

obj DraftQuiz {
    has questions: list[DraftQuestion];
}

def write_quiz(seeds: list[QuizSeed]) -> DraftQuiz by llm(max_tokens=7000);

sem write_quiz = "Write a study quiz: exactly one question for each seed, in the seed's order and "
    "of the seed's kind. Base every question and answer only on the seed's excerpt and definition "
    "from the student's own notes; never use outside facts. Test understanding, not trivia.";
sem write_quiz.seeds = "The concepts to test, each with its definition, the kind of question to "
    "write and an excerpt of the student's notes about it.";

obj Grade {
    has score: float,
        right: list[str],
        missing: list[str],
        feedback: str;
}

sem Grade.score = "From 0 to 1: how complete and correct the student's answer is compared with the "
    "expected answer. 1 is fully correct, 0.5 partly correct, 0 wrong or empty. Be fair: wording "
    "does not need to match.";
sem Grade.right = "What the student got right, as short points. Empty if nothing.";
sem Grade.missing = "What is missing or wrong, as short points. Empty if nothing.";
sem Grade.feedback = "Two or three friendly sentences to the student explaining the grade, based "
    "on the notes.";

def grade_answer(
    question: str, expected_answer: str, student_answer: str, notes_excerpt: str
) -> Grade by llm(max_tokens=1000);

sem grade_answer = "Grade a student's short answer to a quiz question, using only the expected "
    "answer and the student's notes as the reference.";
sem grade_answer.question = "The quiz question.";
sem grade_answer.expected_answer = "A model answer from the notes.";
sem grade_answer.student_answer = "What the student wrote.";
sem grade_answer.notes_excerpt = "The part of the student's notes the question is based on.";

obj Passage {
    has number: int,
        note: str,
        text: str;
}

obj DialogueTurn {
    has role: str,
        text: str;
}

glob TUTOR_RULES: str = "You are StudyGraph's tutor. You answer a student's questions using ONLY "
    "the passages from their own lecture notes that you are given, never outside knowledge. Rules: "
    "(1) After every sentence that uses the notes, cite the note it came from as [n], where n is "
    "the passage's number. (2) If the passages do not contain the answer, say plainly that their "
    "notes do not cover it, and suggest what notes they could upload; do not guess or answer from "
    "general knowledge. (3) If the notes cover only part of the question, answer that part and say "
    "what is missing. (4) Be clear, friendly and concise: short paragraphs or '-' bullet lists, no "
    "headings, no markdown tables.";

def tutor_answer(
    question: str, passages: list[Passage], concepts: list[str], recent_dialogue: list[DialogueTurn]
) -> Iterator[ByEvent] by llm(max_tokens=1500, system_prompt=TUTOR_RULES);

sem tutor_answer = "Answer the student's question from their notes, citing each note used as [n].";
sem tutor_answer.question = "The student's question.";
sem tutor_answer.passages = "Passages from the student's notes that may answer it; number is the "
    "note's citation number and note its title. Empty when nothing in the notes matches.";
sem tutor_answer.concepts = "Names of concepts in this course, for context.";
sem tutor_answer.recent_dialogue = "The last few turns of this chat, oldest first, for follow-up "
    "questions.";

obj ConceptStat {
    has name: str,
        mastery: float,
        reviews: int,
        last_score: float,
        difficulty: str;
}

obj QuizStat {
    has day: str,
        score: float,
        questions: int;
}

obj WeeklyReview {
    has summary: str,
        strong_areas: list[str],
        weak_areas: list[str],
        next_steps: list[str];
}

sem WeeklyReview.summary = "Two or three encouraging sentences on how the week went, mentioning "
    "concrete numbers.";
sem WeeklyReview.strong_areas = "Up to 5 concepts or topics the student is strong in, each with a "
    "few words why. Empty if none yet.";
sem WeeklyReview.weak_areas = "Up to 5 concepts or topics that need work, each with a few words "
    "why.";
sem WeeklyReview.next_steps = "3 to 5 specific, actionable things to study next, naming concepts, "
    "e.g. 'Review Krebs Cycle: you scored 0% last time'.";

def weekly_review(
    course: str,
    concepts: list[ConceptStat],
    quizzes_this_week: list[QuizStat],
    study_days_this_week: int,
) -> WeeklyReview by llm(max_tokens=1500);

sem weekly_review = "Write a student's weekly study summary for one course from their mastery "
    "data. Mastery is 0 to 1; reviews 0 means never quizzed (treat as not yet learned); last_score "
    "-1 means no score yet. Base everything only on the data given.";
