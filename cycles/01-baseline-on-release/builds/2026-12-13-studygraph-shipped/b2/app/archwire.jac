graph layers {
    layer shared { model | srs | text | force; }
    layer service { svc.*; }
    layer ui { ui.*; }
    layer pages { web | pages.*; }
}

graph spaces {
    space api: native { svc.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    edge Shared: shared --> service | ui | pages;
    edge Calls: service --> ui | pages;
    edge Parts: ui --> pages;

    model ++> srs { Band }
    model ++> svc.store {
        Difficulty,
        LinkView,
        NoteStatus,
        Relation,
        QuestionKind,
        CiteView,
        TurnState,
        SummaryView,
    }
    model ++> svc.brain { Difficulty, Relation, QuestionKind }
    model ++> svc.mapping { ConceptView, GraphView, LinkView, SourceView }
    srs ++> svc.mapping { band_of }
    text ++> svc.store { same_name }
    text ++> svc.reading { pieces }
    svc.brain ++> svc.mapping { Brief, FoundConcept, find_links, suggest_links, trouble }
    svc.brain ++> svc.reading { extract_concepts, trouble, transcribe }
    svc.store ++> svc.mapping {
        Concept,
        Course,
        FoundIn,
        Linked,
        Note,
        can_link,
        concept_named,
        concepts_of,
        course_of,
    }
    svc.mapping ++> svc.reading { keep_concept, link_note }
    svc.mapping ++> svc.api { concepts_in, drop_note, mastery_of }
    model ++> svc.reading { NoteStatus }
    model ++> svc.api { CourseView, NoteDetail, NoteStatus, NoteView }
    svc.pdf ++> svc.reading { PdfProblem, pdf_text, pdf_parts }
    svc.store ++> svc.reading { Course, Note, concepts_of }
    svc.store ++> svc.api {
        Course,
        Note,
        add_course,
        clean_name,
        course_of,
        courses,
        note_of,
        notes_of,
        concepts_of,
        quizzes_of,
        turns_of,
    }
    svc.reading ++> svc.api { is_running, start_reading, stop_course }

    model ++> ui.notes { NoteDetail, NoteStatus, NoteView }
    model ++> ui.shell { CourseView }
    model ++> pages.index | pages.course { CourseView }
    svc.api ++> ui.notes {
        add_file_note,
        add_text_note,
        delete_note,
        list_notes,
        read_note,
        retry_note,
    }
    svc.api ++> ui.shell { create_course, list_courses }
    svc.api ++> pages.index { list_courses }
    svc.api ++> pages.course { delete_course, list_courses, rename_course }
    model ++> ui.map { ConceptView, GraphView, LinkView, Relation }
    force ++> ui.map { Spot, place }
    svc.mapping ++> ui.map { course_graph, settle_idea, suggest_missing }
    ui.kit ++> ui.map { Empty, Icon, Problem, Spinner, day_text, percent, said }
    ui.notes ++> ui.map { NoteDialog }
    ui.map ++> pages.course { MapTab }
    ui.kit ++> ui.auth { Problem, said }
    ui.kit ++> ui.notes { Dialog, Icon, Problem, Spinner, courses_changed, day_text, percent, said }
    ui.kit ++> ui.shell { Icon, Problem, Spinner, courses_changed, said, tz }
    ui.auth ++> ui.shell { Mark }
    ui.kit ++> pages.layout { Spinner }
    ui.auth ++> pages.layout { AuthScreen }
    ui.shell ++> pages.layout { Shell, first_theme }
    ui.kit ++> pages.index { Empty, Problem, Spinner, said, tz, percent }
    ui.kit ++> pages.course { Icon, Problem, Spinner, courses_changed, said, tz, Empty }
    ui.notes ++> pages.course { NotesTab }
    model ++> svc.quiz { ConceptView, QuestionKind, QuestionView, QuizBrief, QuizHome, QuizView }
    srs ++> svc.quiz { is_due, next_review }
    text ++> svc.quiz { pieces, rank }
    svc.store ++> svc.quiz {
        Concept,
        Course,
        FoundIn,
        Question,
        Quiz,
        concepts_of,
        course_of,
        quizzes_of,
    }
    svc.brain ++> svc.quiz { Ask, Grade, Written, grade_answer, trouble, write_quiz }
    svc.mapping ++> svc.quiz { concept_view }
    svc.quiz ++> svc.api { due_in }
    model ++> ui.quiz { QuestionKind, QuestionView, QuizHome, QuizView }
    srs ++> ui.quiz { band_of }
    svc.quiz ++> ui.quiz { answer_question, drop_quiz, open_quiz, quiz_home, start_quiz }
    ui.kit ++> ui.quiz {
        Empty,
        Icon,
        Problem,
        Spinner,
        courses_changed,
        day_text,
        percent,
        said,
        tz,
    }
    ui.quiz ++> pages.course { QuizTab }
    model ++> svc.chat { CiteView, TurnState, TurnView, TutorPiece }
    text ++> svc.chat { cited, pieces, rank }
    svc.store ++> svc.chat {
        Course,
        FoundIn,
        Note,
        Turn,
        concepts_of,
        course_of,
        notes_of,
        turns_of,
    }
    svc.brain ++> svc.chat { Earlier, KnownConcept, Passage, trouble, tutor }
    model ++> ui.tutor { CiteView, NoteView, TurnState, TurnView, TutorPiece }
    svc.api ++> ui.tutor { list_notes }
    svc.chat ++> ui.tutor { ask_tutor, list_turns }
    ui.kit ++> ui.tutor { Empty, Icon, Problem, Spinner, said }
    ui.notes ++> ui.tutor { NoteDialog }
    ui.tutor ++> pages.course { TutorTab }
    model ++> svc.progress { DayView, ProgressView, SummaryView }
    srs ++> svc.progress { DAY, band_of, day_of, streak_of }
    svc.store ++> svc.progress { Linked, Quiz, concepts_of, course_of, courses, quizzes_of }
    svc.brain ++> svc.progress { QuizDay, Standing, trouble, week_report }
    svc.mapping ++> svc.progress { concept_view, mastery_of }
    svc.quiz ++> svc.progress { weakest_first }
    svc.api ++> svc.progress { course_view }
    model ++> ui.progress { Band, DayView, ProgressView, SummaryView }
    srs ++> ui.progress { band_of }
    svc.progress ++> ui.progress { progress_of, write_summary }
    ui.kit ++> ui.progress { Empty, Icon, Problem, Spinner, day_text, percent, said, tz }
    ui.progress ++> pages.course { ProgressTab }
    srs ++> pages.index { band_of }
}
