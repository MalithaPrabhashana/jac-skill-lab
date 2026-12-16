graph layers {
    layer shared { shared.*; }
    layer ai { ai.*; }
    layer study { study.*; }
    layer ui { ui.*; }
    layer pages { web | pages.*; }
}

graph spaces {
    space api: native { ai.* | study.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    edge Types: shared --> ai | study | ui | pages;
    edge Answers: ai --> study;
    edge Calls: study --> ui | pages;
    edge Parts: ui --> pages;

    shared.views ++> study.records { Difficulty, Relation, Stage }
    shared.views ++> ai.mapper { Difficulty, Relation }
    shared.text ++> study.notes { split_text }
    shared.views ++> study.courses { CourseCard }
    shared.views ++> study.notes { NoteCard, NotePage, Stage }

    study.records ++> study.library { Course, HasNote, Note, Studies }
    study.records ++> study.courses { Course, HasNote, Studies }
    study.records ++> study.concepts { Concept, Course, HasConcept, Mentions, Note, Relates }
    study.records ++> study.notes { Course, HasNote, Mentions, Note }
    study.library ++> study.courses { my_course, my_courses, required }
    study.library ++> study.notes { my_course, my_courses, note_in, required }
    study.library ++> study.concepts { my_course }
    study.concepts ++> study.courses { concepts_of, course_mastery, due_now }
    study.concepts ++> study.notes {
        apply_links,
        concepts_of,
        forget_note,
        known_concepts,
        linked_pairs,
        merge_concept,
    }
    shared.views ++> study.concepts { ConceptCard, ConceptMap, LinkCard, Relation, Source }
    ai.mapper ++> study.concepts { FoundConcept, FoundLink, KnownConcept, suggest_missing }
    ai.mapper ++> study.notes { extract_concepts, link_concepts }
    ai.trouble ++> study.concepts { explain_ai_error }

    ai.reader ++> study.notes { UnreadableNote, read_note_file }
    ai.trouble ++> study.notes { explain_ai_error }

    ui.theme ++> web { apply_theme, saved_theme }
    ui.kit ++> ui.theme { Icon }
    ui.kit ++> ui.signin { Problem, told }
    ui.kit ++> ui.courses { Confirm, Dialog, Icon, Problem, courses_changed, told }
    ui.kit ++> ui.notes { Busy, Confirm, Icon, Problem, count, courses_changed, day, told }
    ui.kit ++> ui.reader { Busy, Dialog, Problem, told }
    ui.reader ++> ui.notes | ui.map { NoteReader }
    shared.views ++> ui.reader { NotePage }
    study.notes ++> ui.reader { open_note }
    shared.mastery ++> ui.mastery { level_of }
    ui.kit ++> ui.mastery { day, percent }
    ui.kit ++> ui.map { Busy, Dialog, Empty, Icon, Problem, count, percent, told }
    ui.mastery ++> ui.map { DIFFICULTIES, MasteryBar, due_word, level_class, level_word }
    ui.layout ++> ui.map { Spot, View, arrange, fitting, label_lines }
    shared.views ++> ui.layout { ConceptCard, LinkCard }
    shared.views ++> ui.map { ConceptCard, ConceptMap, LinkCard, Relation, Source }
    study.concepts ++> ui.map { add_link, concept_map, suggest_links }
    ui.map ++> pages.course { MapTab }
    shared.views ++> ui.courses { CourseCard }
    shared.views ++> ui.notes { NoteCard, Stage }
    study.courses ++> ui.courses { create_course, delete_course, rename_course }
    study.notes ++> ui.notes { add_note, delete_note, list_notes, retry_note, watch_notes }

    ui.kit ++> pages.layout { Busy, Icon, Problem, told }
    ui.theme ++> pages.layout { ThemeToggle }
    ui.signin ++> pages.layout { Brand, SignIn }
    shared.views ++> pages.layout | pages.index | pages.course { CourseCard }
    study.courses ++> pages.layout | pages.index { list_courses }
    study.courses ++> pages.course { open_course }
    ui.kit ++> pages.index { Busy, Empty, Problem, count, told }
    ui.courses ++> pages.index { NewCourse }
    ui.kit ++> pages.course { Busy, Icon, Problem, told }
    ui.courses ++> pages.course { CourseTitle }
    ui.notes ++> pages.course { NotesTab }

    study.records ++> study.quizzes {
        Asks,
        Concept,
        Course,
        HasQuiz,
        Mentions,
        Question,
        Quiz,
        Tests,
    }
    study.library ++> study.quizzes { my_course }
    study.concepts ++> study.quizzes { concept_key, concepts_of, due_now }
    shared.mastery ++> study.quizzes { Level, after_review, level_of }
    shared.views ++> study.quizzes { QuestionView, QuizHome, QuizSummary, QuizView, ReviewNext }
    ai.examiner ++> study.quizzes { QuestionBrief, WrittenQuestion, grade_answer, write_questions }
    ai.trouble ++> study.quizzes { explain_ai_error }

    study.quizzes ++> ui.quiz { answer_question, end_quiz, open_quiz, quiz_home, start_quiz }
    shared.views ++> ui.quiz { QuestionView, QuizHome, QuizView }
    ui.kit ++> ui.quiz { Busy, Empty, Problem, count, courses_changed, day, percent, told }
    ui.mastery ++> ui.quiz { MasteryBar, due_word, level_class }
    ui.quiz ++> pages.course { QuizTab }

    ai.mapper ++> ai.tutor { KnownConcept }
    ai.search ++> ai.tutor { Passage }
    ai.search ++> study.tutor { NoteSearch, Passage }
    ai.tutor ++> study.tutor { Turn, tutor_answer }
    ai.trouble ++> study.tutor { explain_ai_error }
    shared.text ++> study.tutor { split_text }
    shared.views ++> study.tutor { ChatView, Citation, ExchangeView, Piece, PieceKind }
    study.records ++> study.tutor { Asked, Cites, Concept, Course, Exchange, HasNote, Note }
    study.library ++> study.tutor { my_course }
    study.concepts ++> study.tutor { concepts_of, known_concepts }

    study.tutor ++> ui.tutor { ask_tutor, clear_chat, open_chat }
    shared.views ++> ui.tutor { ChatView, Citation, ExchangeView, Piece, PieceKind }
    ui.kit ++> ui.tutor { Busy, Confirm, Empty, Icon, Problem, told }
    ui.reader ++> ui.tutor { NoteReader }
    ui.tutor ++> pages.course { TutorTab }

    shared.views ++> study.progress { ConceptProgress, ProgressView, QuizDay, SummaryView }
    shared.days ++> study.progress { day_number, streak }
    shared.mastery ++> study.progress { level_of }
    study.records ++> study.progress { Asks, Concept, Course, HasSummary, Quiz, Summary }
    study.library ++> study.progress { my_course, my_courses }
    study.concepts ++> study.progress { concepts_of, course_mastery, due_now }
    study.quizzes ++> study.progress { finished_quizzes }
    ai.coach ++> study.progress { ConceptState, WeekAnswer, write_week }
    ai.trouble ++> study.progress { explain_ai_error }

    study.progress ++> ui.progress { course_progress, write_summary }
    shared.views ++> ui.progress { ConceptProgress, ProgressView, QuizDay, SummaryView }
    ui.kit ++> ui.progress { Busy, Empty, Icon, Problem, count, day, percent, told }
    ui.mastery ++> ui.progress { MasteryBar, due_word, level_class }
    ui.progress ++> pages.course { ProgressTab }
    ui.progress ++> pages.index { StreakBadge, zone }
    ui.mastery ++> pages.index { MasteryBar }
    study.progress ++> pages.index { my_streak }
}
