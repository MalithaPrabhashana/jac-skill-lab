graph layers {
    """What every part stands on: the shapes that cross, the kept graph and the model's answers."""
    layer base { model | kept | ai; }
    """What the server does for a signed-in student: courses, notes, concept map, quizzes, tutor and progress."""
    layer service { courses | notes | concepts | quizzes | tutor | progress; }
    """What the student sees: the entry, the pages and the parts they are built of."""
    layer screen { web | ui.* | pages.*; }
}

graph spaces {
    space api: native { kept | ai | courses | notes | concepts | quizzes | tutor | progress; }
    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    """The server reads the shapes, the kept graph and the model."""
    edge Ground: base --> service | screen;
    """The pages call the server's endpoints."""
    edge Calls: service --> screen;

    model ++> kept { CourseView, NoteView, NoteRef, ConceptNode, ConceptLink, ConceptGraph }
    model ++> concepts { ConceptGraph, LinkSuggestion }
    model ++> courses { CourseView }
    model ++> notes { NoteView, NoteText, Progress }
    kept ++> courses { Course, now_iso, my_courses, my_course, course_view, course_notes }
    kept ++> notes {
        Note,
        FoundIn,
        now_iso,
        my_course,
        my_note,
        note_view,
        course_notes,
        course_concepts,
        merge_concept,
        link_by_name,
        link_lines,
    }
    kept ++> concepts {
        Relates,
        my_course,
        my_concept,
        course_concepts,
        find_concept,
        link_concepts,
        unlink_concepts,
        link_lines,
        course_graph,
    }
    ai ++> notes {
        transcribe,
        extract_concepts,
        find_relations,
        ConceptBrief,
        difficulty_text,
        kind_text,
    }
    ai ++> concepts { suggest_links, ConceptBrief, kind_text }
    model ++> quizzes {
        QuizQuestion,
        AnswerResult,
        QuizStart,
        ResultRow,
        ReviewItem,
        QuizSummary,
        QuizHistoryRow,
        QuizOverview,
    }
    kept ++> quizzes {
        Course,
        Concept,
        QuizItem,
        QuizSession,
        now_iso,
        my_course,
        course_concepts,
        concept_key,
        is_due,
        review,
        concept_excerpt,
        mark_active,
    }
    model ++> tutor { Citation, ChatTurn, ChatPiece }
    model ++> progress { ConceptMastery, DayCount, WeeklyView, ProgressView }
    kept ++> progress {
        Course,
        QuizSession,
        WeeklyNote,
        my_course,
        my_courses,
        course_concepts,
        course_view,
        today,
        now_iso,
        days_from_today,
        is_due,
        my_profile,
        local_day,
    }
    ai ++> progress { weekly_report, WeekStats, ConceptStat }
    kept ++> tutor { Course, my_course, course_notes, course_concepts, now_iso, mark_active }
    ai ++> tutor { tutor_reply, Source, ConceptBrief }
    ai ++> quizzes { write_quiz, grade_answer, QuizConcept, QuestionDraft, QuestionKind }

    model ++> ui.sidebar | pages.index { CourseView }
    model ++> pages.course { CourseView }
    model ++> ui.notes { NoteView, NoteText, Progress }
    courses ++> ui.sidebar | pages.index { list_courses, create_course }
    courses ++> pages.course { get_course, rename_course, delete_course }
    notes ++> ui.notes {
        upload_note,
        add_text_note,
        list_notes,
        read_note,
        delete_note,
        process_note,
    }

    ui.common ++> pages.index { Spinner, EmptyState, ErrorBox, emit }
    ui.common ++> pages.course { Spinner, ErrorBox, emit }
    ui.common ++> pages.layout { Spinner }
    ui.common ++> ui.sidebar { ErrorBox, emit }
    ui.common ++> ui.notes { Spinner, EmptyState, ErrorBox, emit, timeago }
    ui.theme ++> pages.layout { load_theme, apply_theme }
    ui.theme ++> ui.sidebar { ThemeToggle }
    ui.auth ++> pages.layout { AuthScreen }
    ui.sidebar ++> pages.layout { Sidebar }
    ui.notes ++> pages.course { NotesTab }
    ui.map ++> pages.course { ConceptMap }
    ui.quiz ++> pages.course { QuizTab }
    ui.tutor ++> pages.course { TutorTab }
    model ++> ui.tutor { ChatTurn, ChatPiece, Citation }
    tutor ++> ui.tutor { chat_history, clear_chat, ask_tutor }
    ui.common ++> ui.tutor { Spinner, EmptyState, ErrorBox }
    model ++> ui.quiz { QuizOverview, QuizStart, AnswerResult, QuizSummary }
    quizzes ++> ui.quiz { quiz_overview, start_quiz, answer_question, finish_quiz, quiz_summary }
    ui.common ++> ui.quiz { Spinner, EmptyState, ErrorBox, emit }
    model ++> ui.map { ConceptGraph, ConceptNode, ConceptLink, LinkSuggestion }
    concepts ++> ui.map { concept_graph, suggest_missing_links, add_link, remove_link }
    ui.common ++> ui.map { Spinner, EmptyState, ErrorBox }
    ui.progress ++> pages.course { ProgressTab }
    model ++> ui.progress { ProgressView, DayCount, WeeklyView, ConceptMastery }
    progress ++> ui.progress { course_progress, weekly_summary }
    ui.common ++> ui.progress { Spinner, EmptyState, ErrorBox, timeago }
}
