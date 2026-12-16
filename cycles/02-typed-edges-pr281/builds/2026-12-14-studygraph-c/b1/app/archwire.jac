graph layers {
    model | svc | web;

    """The routes of the site: the overview, a course with its tabs, and the shell around them."""
    layer screens { pages.*; }

    """The components the routes are built from: sign-in, the tabs, and shared pieces."""
    layer views { ui.*; }
}

graph spaces {
    space api: native { svc; }
    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    """The shared value types reach every part of the site."""
    edge Types: model --> views | screens;
    """The pages and components call the server's endpoints."""
    edge Calls: svc --> views | screens;
    """The routes are built from the components."""
    edge Parts: views --> screens;

    model ++> svc {
        Outcome,
        CourseInfo,
        NoteInfo,
        NoteDetail,
        Progress,
        NoteRef,
        ConceptInfo,
        LinkInfo,
        GraphView,
        LinkSuggestions,
        QuizQuestion,
        QuizView,
        QuizBrief,
        QuizHome,
        QuizStart,
        ConceptResult,
        QuizSummary,
        ChatTurn,
        ChatPiece,
        TutorState,
        MasteryBands,
        CourseMastery,
        DayActivity,
        WeeklySummary,
        ProgressView,
    }
    model ++> ui.notes { NoteInfo, NoteDetail, Progress }
    model ++> pages.layout | pages.index | pages.course { CourseInfo }

    svc ++> pages.layout { list_courses, create_course }
    svc ++> pages.index { list_courses }
    svc ++> pages.course { get_course, update_course, delete_course }
    svc ++> ui.notes { list_notes, get_note, delete_note, add_text_note, add_note, process_note }

    ui.common ++> ui.notes { Spinner, ErrorBox, EmptyState, ProgressBar, error_text, when }
    ui.common ++> pages.layout { Spinner, error_text, mastery_band }
    ui.common ++> pages.index { Spinner, ErrorBox, EmptyState, error_text, mastery_band, pct }
    ui.common ++> pages.course { Spinner, ErrorBox, EmptyState, error_text, pct }
    ui.auth ++> pages.layout { AuthScreen }
    ui.notes ++> pages.course { NotesTab }
    ui.notes ++> ui.conceptmap { NoteViewer }
    ui.conceptmap ++> pages.course { ConceptMap }
    ui.quiz ++> pages.course { QuizTab }
    ui.tutor ++> pages.course { TutorTab }
    ui.progress ++> pages.course { ProgressTab }
    model ++> ui.progress { MasteryBands, DayActivity, WeeklySummary, ProgressView }
    svc ++> ui.progress { progress, weekly_summary }
    ui.common ++> ui.progress {
        Spinner,
        ErrorBox,
        EmptyState,
        error_text,
        mastery_band,
        mastery_label,
        pct,
        when,
    }
    ui.notes ++> ui.tutor { NoteViewer }
    model ++> ui.tutor { ChatTurn, ChatPiece, TutorState, NoteRef }
    svc ++> ui.tutor { tutor_state, ask_tutor, clear_chat }
    ui.common ++> ui.tutor { Spinner, ErrorBox, error_text }
    model ++> ui.quiz { QuizQuestion, QuizView, QuizHome, QuizStart, QuizSummary }
    svc ++> ui.quiz {
        quiz_home,
        start_quiz,
        answer_question,
        finish_quiz,
        quiz_summary,
        abandon_quiz,
    }
    ui.common ++> ui.quiz {
        Spinner,
        ErrorBox,
        EmptyState,
        error_text,
        mastery_band,
        mastery_label,
        pct,
        when,
    }
    model ++> ui.conceptmap { ConceptInfo, LinkInfo, GraphView, LinkSuggestions, Outcome }
    svc ++> ui.conceptmap { get_graph, suggest_links, add_link, remove_link }
    ui.common ++> ui.conceptmap {
        Spinner,
        ErrorBox,
        EmptyState,
        error_text,
        mastery_band,
        mastery_label,
        pct,
        when,
    }
}
