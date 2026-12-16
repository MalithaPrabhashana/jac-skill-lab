graph layers {
    schema;

    """The server: each student's courses, notes, concept graph, quizzes, tutor and progress, and the AI calls."""
    layer backend { srv.*; }

    """The parts the pages are built from: the shell, the tabs of a course, and small shared pieces."""
    layer parts { ui.*; }

    """The pages: the home page, a course's tabs, and the layout that signs the student in."""
    layer screens { pages.*; }
}

graph spaces {
    space api: native { srv.*; }
    space site: browser { entry ui.web; ui.* | pages.*; }

    app studygraph { run api; serve site; }
}

graph import {
    edge Shapes: schema --> backend | parts | screens;
    edge Calls: backend --> parts | screens;
    edge Builds: parts --> screens;

    schema ++> srv.store { CourseView, NoteView }
    schema ++> srv.courses { CourseView, NoteView, NoteText, Progress }

    srv.store ++> srv.courses {
        Course,
        Note,
        Mentions,
        new_id,
        now_iso,
        my_courses,
        my_course,
        course_notes,
        course_concepts,
        find_note,
        log_activity,
        note_view,
        course_view,
    }
    srv.ai ++> srv.courses { transcribe, extract_concepts }
    srv.concepts ++> srv.courses { split_text, ingest, link_concepts }
    srv.store ++> srv.concepts {
        Course,
        Note,
        Concept,
        Mentions,
        Relates,
        new_id,
        now_iso,
        my_course,
        course_concepts,
    }
    srv.ai ++> srv.concepts {
        Level,
        ConceptDraft,
        Relation,
        ConceptBrief,
        LinkDraft,
        find_links,
        suggest_links,
    }
    schema ++> srv.concepts {
        MapNode,
        MapLink,
        MapData,
        SourceRef,
        LinkRef,
        ConceptDetail,
        LinkSuggestion,
    }
    srv.concepts ++> ui.conceptmap { concept_map, concept_detail, suggest_missing_links, add_link }
    schema ++> ui.conceptmap { MapNode, MapLink, MapData, ConceptDetail, LinkSuggestion }
    ui.kit ++> ui.conceptmap { Spinner, ErrorBox, EmptyState, error_text, mastery_color, pct }
    ui.conceptmap ++> pages.course { ConceptMapTab }

    srv.courses ++> ui.shell { list_courses, create_course }
    schema ++> ui.shell { CourseView }

    srv.courses ++> ui.notes {
        list_notes,
        upload_note,
        add_text_note,
        get_note,
        delete_note,
        process_note,
    }
    schema ++> ui.notes { NoteView, NoteText, Progress }

    srv.courses ++> pages.course { get_course, rename_course, delete_course }
    schema ++> pages.course { CourseView }
    srv.courses ++> pages.index { list_courses, create_course }
    schema ++> pages.index { CourseView }

    ui.kit ++> ui.shell { Spinner, ErrorBox, error_text, mastery_color }
    ui.kit ++> ui.notes { Spinner, ErrorBox, EmptyState, error_text, courses_changed }
    ui.kit ++> pages.index {
        Spinner,
        ErrorBox,
        EmptyState,
        error_text,
        courses_changed,
        mastery_color,
        pct,
    }
    ui.kit ++> pages.course { Spinner, ErrorBox, error_text, courses_changed }
    ui.shell ++> pages.layout { Sidebar, ThemeToggle }
    ui.auth ++> pages.layout { AuthScreen }
    ui.notes ++> pages.course { NotesTab }

    srv.store ++> srv.quiz {
        Course,
        Concept,
        Mentions,
        Quiz,
        QuizItem,
        new_id,
        now_iso,
        my_course,
        course_concepts,
        is_due,
        log_activity,
    }
    srv.ai ++> srv.quiz { QuizConcept, QuestionKind, write_quiz, grade_answer }
    schema ++> srv.quiz {
        QuizQuestion,
        AnswerResult,
        QuizState,
        ReviewItem,
        QuizSummary,
        QuizHistoryItem,
        QuizOverview,
    }
    srv.quiz ++> ui.quiz { quiz_overview, start_quiz, get_quiz, answer_question, finish_quiz }
    schema ++> ui.quiz { QuizOverview, QuizState, AnswerResult, QuizSummary }
    ui.kit ++> ui.quiz {
        Spinner,
        ErrorBox,
        EmptyState,
        error_text,
        mastery_color,
        pct,
        courses_changed,
    }
    ui.quiz ++> pages.course { QuizTab }

    schema ++> srv.store { ChatEntry }
    srv.store ++> srv.tutor {
        Course,
        Note,
        Chat,
        new_id,
        now_iso,
        my_course,
        course_notes,
        course_concepts,
        log_activity,
    }
    srv.ai ++> srv.tutor { Excerpt, Turn, ConceptBrief, tutor_reply }
    schema ++> srv.tutor { ChatEntry, ChatPiece }
    srv.tutor ++> ui.tutor { chat_history, clear_chat, ask_tutor }
    schema ++> ui.tutor { ChatEntry, ChatPiece }
    ui.kit ++> ui.tutor { Spinner, ErrorBox, error_text }
    ui.tutor ++> pages.course { TutorTab }

    srv.store ++> srv.progress {
        Course,
        Concept,
        Activity,
        Summary,
        now_iso,
        my_courses,
        my_course,
        course_concepts,
        is_due,
    }
    srv.ai ++> srv.progress { ConceptLine, StudyStats, weekly_summary }
    schema ++> srv.progress { ConceptStat, DayStat, CourseStat, SummaryView, ProgressReport }
    srv.progress ++> ui.progress { course_progress, make_summary }
    schema ++> ui.progress { DayStat, SummaryView, ProgressReport }
    ui.kit ++> ui.progress {
        Spinner,
        ErrorBox,
        EmptyState,
        error_text,
        mastery_band,
        mastery_color,
        pct,
    }
    ui.progress ++> pages.course { ProgressTab }
}
