graph layers {
    shared;

    """The server: each user's study graph, and what the language model is asked."""
    layer server { study | ai | srs; }

    """The browser: the entry, the pages and the components they are drawn with."""
    layer screen { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { study | ai | srs; }
    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    """The records shared by the server and the pages."""
    edge Types: shared --> server | screen;
    """The pages call the server's endpoints."""
    edge Calls: server --> screen;

    shared ++> study {
        CourseView,
        NoteView,
        NoteBody,
        Step,
        ConceptView,
        LinkView,
        MapData,
        NoteRef,
        LinkedConcept,
        ConceptDetail,
        LinkSuggestion,
        QuestionView,
        QuizView,
        QuizSummary,
        QuizHome,
        ResultItem,
        QuizResult,
        ChatTurnView,
        ChatPiece,
        DayStat,
        ScorePoint,
        CourseProgress,
        WeeklySummary,
        ProgressView,
    }
    ai ++> study {
        transcribe_document,
        extract_concepts,
        link_concepts,
        suggest_links,
        FoundConcept,
        FoundLink,
        ConceptBrief,
        write_quiz,
        grade_answer,
        QuizSource,
        QKind,
        tutor,
        Passage,
        PastTurn,
        weekly_summary,
        ConceptStanding,
        WeekActivity,
    }
    srs ++> study { next_review, pick_order, SrsItem }

    shared ++> pages.index | pages.layout | pages.course | ui.sidebar { CourseView }
    shared ++> ui.notes { NoteView, NoteBody, Step }

    study ++> pages.index { list_courses, create_course }
    study ++> pages.layout { list_courses }
    study ++> pages.course { list_courses, rename_course, delete_course }
    study ++> ui.sidebar { create_course }
    study ++> ui.notes {
        list_notes,
        upload_note,
        add_text_note,
        delete_note,
        process_note,
        note_body,
    }

    ui.common ++> pages.index {
        Spinner,
        EmptyState,
        ErrorBox,
        band_color,
        mastery_band,
        percent,
        error_text,
    }
    ui.common ++> pages.layout { Spinner, ErrorBox, error_text }
    ui.common ++> pages.course { Spinner, EmptyState, ErrorBox, error_text }
    ui.common ++> ui.sidebar { band_color, mastery_band, error_text }
    ui.common ++> ui.notes { Spinner, EmptyState, ErrorBox, ProgressBar, error_text }
    ui.common ++> ui.map {
        Spinner,
        EmptyState,
        ErrorBox,
        band_color,
        band_label,
        mastery_band,
        percent,
        error_text,
    }
    ui.common ++> ui.progress {
        Spinner,
        EmptyState,
        ErrorBox,
        band_color,
        band_label,
        mastery_band,
        percent,
        error_text,
    }
    shared ++> ui.progress {
        ProgressView,
        DayStat,
        ScorePoint,
        CourseProgress,
        WeeklySummary,
        ConceptView,
    }
    study ++> ui.progress { progress, weekly_report }
    ui.common ++> ui.tutor { Spinner, ErrorBox, error_text }
    shared ++> ui.tutor { ChatTurnView, ChatPiece }
    study ++> ui.tutor { chat_history, clear_chat, ask_tutor }
    ui.common ++> ui.quiz {
        Spinner,
        EmptyState,
        ErrorBox,
        ProgressBar,
        band_color,
        mastery_band,
        percent,
        error_text,
    }
    shared ++> ui.quiz { QuizHome, QuizView, QuestionView, QuizResult }
    study ++> ui.quiz { quiz_home, start_quiz, answer_question, finish_quiz, quiz_result }
    shared ++> ui.map { MapData, ConceptDetail, LinkSuggestion }
    study ++> ui.map { concept_map, concept_detail, suggest_missing_links, add_link }

    ui.auth ++> pages.layout { AuthScreen }
    ui.sidebar ++> pages.layout { Sidebar }
    ui.notes ++> pages.course { NotesTab }
    ui.map ++> pages.course { MapTab }
    ui.quiz ++> pages.course { QuizTab }
    ui.tutor ++> pages.course { TutorTab }
    ui.progress ++> pages.course { ProgressTab }
}
