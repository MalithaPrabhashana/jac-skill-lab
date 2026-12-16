graph layers {
    common.types;

    """The server: each student's graph of courses and notes, the AI calls, and the endpoints the pages call."""
    layer backend {
        server.graph
            | server.ai
            | server.courses
            | server.notes
            | server.concepts
            | server.quiz
            | server.tutor
            | server.progress;
    }

    """The web pages: the layout with its sidebar, the course tabs, and the components they are drawn with."""
    layer frontend { web | ui.* | pages.*; }
}

graph spaces {
    space api: native { server.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    """The pages call the server's endpoints; the server never calls the pages."""
    edge Calls: backend --> frontend;
    """Both sides speak the shared types."""
    edge Types: common.types --> backend | frontend;

    common.types ++> server.graph { CourseInfo, NoteInfo, ConceptInfo, LinkInfo }
    common.types ++> server.courses { CourseInfo }
    common.types ++> server.notes { NoteInfo, Progress }
    common.types ++> server.concepts { ConceptMap, NoteRef, Suggestions, SuggestedLink }
    common.types ++> ui.concept_map {
        ConceptMap,
        ConceptInfo,
        LinkInfo,
        Suggestions,
        SuggestedLink,
    }

    server.graph ++> server.courses {
        Course,
        my_courses,
        owned_course,
        course_info,
        clean_name,
        now,
        remove_course,
    }
    server.graph ++> server.notes {
        Course,
        Note,
        owned_course,
        owned_note,
        notes_of,
        note_info,
        clean_name,
        now,
        Concept,
        concepts_of,
        name_key,
        connect,
        forget_source,
    }
    server.ai ++> server.notes {
        read_document,
        ai_failure,
        extract_concepts,
        relate_concepts,
        FoundSet,
        FoundLinks,
        level_name,
        kind_name,
    }
    server.graph ++> server.concepts {
        Concept,
        owned_course,
        owned_concept,
        concepts_of,
        notes_of,
        concept_info,
        link_infos,
        linked,
        connect,
        name_key,
        Rel,
    }
    server.ai ++> server.concepts { propose_links, Brief, ai_failure, kind_name }
    server.concepts ++> ui.concept_map { concept_map, suggest_links, add_link, remove_link }
    ui.common ++> ui.concept_map {
        Spinner,
        ErrorBox,
        EmptyState,
        error_text,
        band,
        band_color,
        band_tone,
        band_label,
        due_text,
    }
    ui.concept_map ++> pages.course { ConceptMapTab }
    common.types ++> server.quiz {
        QuizView,
        QuestionView,
        QuizStart,
        AnswerResult,
        ReviewItem,
        QuizResults,
        QuizOverview,
    }
    server.graph ++> server.quiz {
        Course,
        Concept,
        Quiz,
        QuizItem,
        owned_course,
        concepts_of,
        notes_of,
        quizzes_of,
        apply_review,
        name_key,
        now,
    }
    server.ai ++> server.quiz { write_questions, grade_answer, Seed, Written, QKind, ai_failure }
    server.quiz ++> ui.quiz_tab {
        quiz_overview,
        start_quiz,
        answer_question,
        finish_quiz,
        abandon_quiz,
    }
    common.types ++> ui.quiz_tab {
        QuizOverview,
        QuizView,
        QuestionView,
        QuizStart,
        AnswerResult,
        QuizResults,
    }
    ui.common ++> ui.quiz_tab {
        Spinner,
        ErrorBox,
        EmptyState,
        error_text,
        when,
        band_color,
        due_text,
    }
    ui.quiz_tab ++> pages.course { QuizTab }
    common.types ++> server.graph { ChatEntry }
    common.types ++> server.tutor { ChatEntry, ChatPiece }
    server.graph ++> server.tutor {
        Course,
        Concept,
        ChatLog,
        owned_course,
        notes_of,
        concepts_of,
        chat_of,
        now,
    }
    server.ai ++> server.tutor { tutor_reply, ai_failure }
    server.tutor ++> ui.tutor_tab { chat_history, tutor_starters, clear_chat, ask_tutor }
    common.types ++> ui.tutor_tab { ChatEntry, ChatPiece }
    ui.common ++> ui.tutor_tab { Spinner, ErrorBox, error_text }
    ui.tutor_tab ++> pages.course { TutorTab }
    common.types ++> server.progress {
        CourseMastery,
        DayCount,
        WeeklySummary,
        SummaryResult,
        ProgressView,
    }
    server.graph ++> server.progress {
        Course,
        Concept,
        Quiz,
        my_courses,
        owned_course,
        concepts_of,
        quizzes_of,
        chat_of,
        course_mastery,
        concept_info,
        now,
    }
    server.ai ++> server.progress { weekly_digest, ai_failure }
    server.progress ++> ui.progress_tab { progress, weekly_summary }
    common.types ++> ui.progress_tab {
        ProgressView,
        CourseMastery,
        DayCount,
        WeeklySummary,
        SummaryResult,
        ConceptInfo,
    }
    ui.common ++> ui.progress_tab {
        Spinner,
        ErrorBox,
        EmptyState,
        error_text,
        when,
        band,
        band_color,
        band_label,
        due_text,
    }
    ui.progress_tab ++> pages.course { ProgressTab }

    common.types ++> ui.sidebar { CourseInfo }
    common.types ++> ui.notes_tab { NoteInfo, Progress }
    common.types ++> pages.index { CourseInfo }
    common.types ++> pages.course { CourseInfo }

    server.courses ++> ui.sidebar { list_courses, create_course }
    server.courses ++> pages.index { list_courses, create_course }
    server.courses ++> pages.course { get_course, rename_course, delete_course }
    server.notes ++> ui.notes_tab {
        list_notes,
        upload_note,
        add_text_note,
        delete_note,
        process_note,
        note_text,
    }

    ui.common ++> ui.sidebar { Spinner, ErrorBox, error_text }
    ui.common ++> ui.auth { Spinner, error_text }
    ui.common ++> ui.notes_tab { Spinner, ErrorBox, EmptyState, error_text, when, courses_changed }
    ui.common ++> pages.layout { Spinner, toggle_theme, start_theme }
    ui.common ++> pages.index { Spinner, ErrorBox, EmptyState, error_text, courses_changed }
    ui.common ++> pages.course { Spinner, ErrorBox, EmptyState, error_text, courses_changed }
    ui.sidebar ++> pages.layout { Sidebar }
    ui.auth ++> pages.layout { AuthScreen }
    ui.notes_tab ++> pages.course { NotesTab }
}
