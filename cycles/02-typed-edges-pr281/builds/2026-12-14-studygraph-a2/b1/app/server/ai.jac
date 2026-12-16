"""What the language model is asked: reading notes, finding concepts and links, quizzing, grading, tutoring."""

import from stdjac { ByError, ByEvent, Message }

def read_document(doc: File, title: str) -> str by llm(max_tokens=16000);

sem read_document = "Transcribe a student's lecture notes into clean plain text. The notes may be "
    "a PDF, a photo of handwritten notes, or a photo of a whiteboard. Keep every fact, definition, "
    "formula, list and heading, in reading order, as Markdown-style plain text. Describe a diagram "
    "briefly in square brackets. Do not add facts that are not in the notes, and do not summarise. "
    "If nothing is legible, answer with an empty string.";
sem read_document.doc = "The uploaded notes file.";
sem read_document.title = "The title the student gave the notes.";

def ai_failure(e: ByError, doing: str) -> str;

enum Level {
    EASY,
    MEDIUM,
    HARD,
}

sem Level.EASY = "A basic term or fact a beginner can learn in one reading.";
sem Level.MEDIUM = "An idea that needs some understanding of other concepts.";
sem Level.HARD = "An abstract, multi-step or mathematical idea that takes real study.";

enum RelKind {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

sem RelKind.PREREQUISITE_OF = "The source must be understood before the target can be (the more "
    "basic idea is the source).";
sem RelKind.PART_OF = "The source is a component, stage, step, structure inside, or kind of the "
    "target (the smaller thing is the source).";
sem RelKind.RELATED_TO = "The two are closely connected in another way (contrast, cause, use).";

obj Found {
    has name: str,
        definition: str,
        difficulty: Level;
}

sem Found.name = "The concept's short name, 1 to 5 words, in the notes' own terms.";
sem Found.definition = "One or two plain sentences defining it, using only what the notes say.";
sem Found.difficulty = "How hard the concept is for a student.";

obj FoundSet {
    has concepts: list[Found];
}

sem FoundSet.concepts = "The key concepts, most important first.";

obj FoundLink {
    has source: str,
        target: str,
        kind: RelKind;
}

sem FoundLink.source = "A concept name copied exactly from the lists given.";
sem FoundLink.target = "Another concept name copied exactly from the lists given.";

obj FoundLinks {
    has links: list[FoundLink];
}

obj Brief {
    has name: str,
        definition: str;
}

obj Proposed {
    has source: str,
        target: str,
        kind: RelKind,
        reason: str;
}

sem Proposed.source = "A concept name copied exactly from the list given.";
sem Proposed.target = "Another concept name copied exactly from the list given.";
sem Proposed.reason = "One short sentence explaining the link, grounded in the definitions.";

obj ProposedSet {
    has links: list[Proposed];
}

def extract_concepts(title: str, text: str, names_to_reuse: list[str]) -> FoundSet by llm(
    max_tokens=8000
);

sem extract_concepts = "Find the key concepts a student must learn from this part of their lecture "
    "notes. A concept is a term, process, principle, structure, law, formula or idea that the "
    "notes explain. Return between 3 and 25 concepts, most important first: always include the "
    "main topic of the notes and every important concept they explain. Write each definition only "
    "from these notes. Skip trivia such as dates, lecturer names, page numbers and course "
    "logistics.";
sem extract_concepts.title = "The title of the notes.";
sem extract_concepts.text = "The notes' text.";
sem extract_concepts.names_to_reuse = "Names the course already uses for concepts. This is only a "
    "spelling guide: it does not mean a concept is already covered, so still list every concept "
    "these notes explain. When a concept you list is the same idea as one of these names (even if "
    "worded differently, abbreviated, or singular versus plural), write exactly that name.";

def relate_concepts(text: str, fresh: list[str], others: list[str]) -> FoundLinks by llm(
    max_tokens=6000
);

sem relate_concepts = "Find how the concepts in a student's notes relate to each other. Use only "
    "the concept names given in `fresh` and `others`, copied exactly. Every link must involve at "
    "least one concept from `fresh`. Read each link as a sentence: '<source> is a prerequisite of "
    "<target>', '<source> is part of <target>', '<source> is related to <target>', and return it "
    "only if that sentence is true as written. For example 'Calvin cycle' PART_OF 'Photosynthesis' "
    "is right and 'Photosynthesis' PART_OF 'Calvin cycle' is wrong. A link must be supported by "
    "the notes or be standard knowledge about these exact concepts. Prefer PREREQUISITE_OF and "
    "PART_OF when they apply; use RELATED_TO otherwise. Return at most 40 links and never link a "
    "concept to itself.";
sem relate_concepts.text = "The notes the fresh concepts came from.";
sem relate_concepts.fresh = "The concepts found in these notes.";
sem relate_concepts.others = "Other concepts the course already has.";

def propose_links(concepts: list[Brief], existing: list[str]) -> ProposedSet by llm(
    max_tokens=4000
);

sem propose_links = "A student's concept map is missing some links. Propose up to 8 meaningful "
    "links between concepts in the list that are not already linked (in either direction). Use "
    "concept names copied exactly from the list. Read each link as the sentence '<source> is a "
    "prerequisite of / part of / related to <target>' and propose it only if that sentence is "
    "true. Prefer links that join separate clusters of the map. Only propose links a teacher would "
    "agree with, based on the definitions.";
sem propose_links.concepts = "Every concept in the course with its definition.";
sem propose_links.existing = "Links that already exist, written 'A -> B'.";

def level_name(l: Level) -> str;

def kind_name(k: RelKind) -> str;

enum QKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

sem QKind.MULTIPLE_CHOICE = "A question with exactly four options, one of them correct.";
sem QKind.SHORT_ANSWER = "A question the student answers in one to three sentences.";

obj Seed {
    has concept: str,
        definition: str,
        excerpt: str,
        kind: QKind;
}

sem Seed.excerpt = "What the student's notes say about the concept. Questions must be answerable "
    "from this.";
sem Seed.kind = "The kind of question to write for this concept.";

obj Written {
    has concept: str,
        prompt: str,
        choices: list[str],
        correct_choice: int,
        model_answer: str,
        explanation: str;
}

sem Written.concept = "The seed's concept name, copied exactly.";
sem Written.prompt = "The question, self-contained and clear. Do not mention 'the notes' or 'the "
    "excerpt'.";
sem Written.choices = "For MULTIPLE_CHOICE: exactly four short, plausible options with one "
    "correct. For SHORT_ANSWER: an empty list.";
sem Written.correct_choice = "For MULTIPLE_CHOICE: the 0-based index of the correct option. For "
    "SHORT_ANSWER: 0.";
sem Written.model_answer = "The ideal answer in one to three sentences, using only the notes.";
sem Written.explanation = "One or two sentences explaining why the answer is right, using only the "
    "notes.";

obj WrittenSet {
    has questions: list[Written];
}

sem WrittenSet.questions = "Exactly one question per seed, in the same order as the seeds.";

obj Marking {
    has score: float,
        feedback: str;
}

sem Marking.score = "From 0.0 (wrong or blank) to 1.0 (complete and correct). Partial answers get "
    "partial credit, e.g. 0.5 when half the key points are there.";
sem Marking.feedback = "Two to four sentences speaking to the student: what they got right, what "
    "was missing or wrong, and the key point to remember. Use only the notes.";

def write_questions(seeds: list[Seed]) -> WrittenSet by llm(max_tokens=9000);

sem write_questions = "Write a quiz for a student from their own lecture notes. Write exactly one "
    "question for each seed, of the seed's kind, testing understanding of that concept (not trivia "
    "about wording). Every question and answer must be answerable only from the seed's excerpt and "
    "definition: never rely on outside facts. Wrong options in multiple-choice questions must be "
    "plausible but clearly wrong according to the notes.";
sem write_questions.seeds = "The concepts to test, each with what the notes say.";

def grade_answer(question: str, model_answer: str, notes: str, answer: str) -> Marking by llm(
    max_tokens=1200
);

sem grade_answer = "Grade a student's short answer to a quiz question fairly, as a supportive "
    "tutor. Judge meaning, not wording or spelling. Base the grade only on the model answer and "
    "the student's notes.";
sem grade_answer.question = "The question asked.";
sem grade_answer.model_answer = "The ideal answer.";
sem grade_answer.notes = "What the student's notes say on this topic.";
sem grade_answer.answer = "The student's answer.";

def tutor_reply(
    question: str, sources: str, concepts: str, history: list[Message]
) -> Iterator[ByEvent] by llm(
    conversation=history,
    max_tokens=1800,
    system_prompt="You are StudyGraph's tutor. You answer a student's questions using ONLY their "
        "own lecture notes, which are given to you as numbered sources with note titles, and the "
        "concept list. Never use outside knowledge to add facts, even if you know them. After each "
        "sentence or bullet that uses a note, cite it exactly as [Note: <note title>] with the "
        "title copied exactly. If the sources do not contain the answer, say plainly that their "
        "notes do not cover this, mention what the notes do cover that is closest, and do not "
        "guess or answer from general knowledge. Keep answers clear and friendly for a student: "
        "short paragraphs or bullet points, at most about 250 words, using **bold** for key terms.",
);

sem tutor_reply = "Answer the student's latest question about their course.";
sem tutor_reply.question = "The student's question.";
sem tutor_reply.sources = "Excerpts from the student's notes that may be relevant, each headed by "
    "its note title. This is the only material you may use.";
sem tutor_reply.concepts = "Concepts from the student's course with their definitions.";

obj Digest {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

sem Digest.overview = "Two or three encouraging sentences to the student about their week: what "
    "they did and how it went, with concrete numbers where useful.";
sem Digest.strong = "Up to 4 concepts or areas they are strong in, each a short phrase naming the "
    "concept and why (e.g. 'Glycolysis: 3 perfect answers'). Empty if nothing is strong yet.";
sem Digest.weak = "Up to 4 concepts or areas that are weak, each a short phrase naming the concept "
    "and the evidence. New concepts never quizzed count as gaps.";
sem Digest.next_steps = "Three to five specific actions for the coming week, most important first, "
    "naming concepts (e.g. 'Quiz yourself on the Calvin cycle'). Suggest StudyGraph actions: take "
    "a quiz, ask the tutor about a concept, review notes, or upload notes for a missing topic.";

def weekly_digest(course: str, stats: str, activity: str) -> Digest by llm(max_tokens=2000);

sem weekly_digest = "Write a student's weekly study summary for one course, like a supportive "
    "tutor. Use only the statistics and activity given: never invent scores or concepts. Mastery "
    "runs from 0 to 1: below 0.5 is weak, 0.5 to 0.8 is learning, 0.8 and up is strong.";
sem weekly_digest.course = "The course name.";
sem weekly_digest.stats = "Every concept in the course with its mastery, number of reviews, last "
    "score, difficulty and when it is next due.";
sem weekly_digest.activity = "What the student did in the last 7 days: quiz answers with scores, "
    "and questions they asked the tutor.";
