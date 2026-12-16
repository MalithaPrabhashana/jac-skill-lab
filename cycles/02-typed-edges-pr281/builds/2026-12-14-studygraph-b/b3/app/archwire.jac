graph layers {
    model;

    """The server: the kept graph of courses, notes and concepts, its endpoints, and the AI functions they call."""
    layer server { svc | ai; }

    """The browser: the app's pages, its shell and the components of each tab."""
    layer client { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { svc | ai; }
    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    """The shared shapes feed both sides."""
    edge Types: model --> server | client;
    """The pages call the server's endpoints."""
    edge Calls: server --> client;

    model ++> svc {
        CourseInfo,
        NoteInfo,
        NoteDetail,
        Progress,
        ConceptInfo,
        LinkInfo,
        ConceptMap,
        LinkedConcept,
        NoteRef,
        ConceptDetail,
        LinkSuggestion,
        SuggestResult,
        QuestionView,
        QuizStart,
        GradeView,
        ReviewItem,
        QuizResult,
        ChatTurn,
        ChatPiece,
        DayCount,
        SummaryInfo,
        SummaryResult,
        ProgressInfo,
        RecentQuiz,
        QuizStatus,
    }
    ai ++> svc {
        FoundConcept,
        ConceptList,
        LinkKind,
        ConceptBrief,
        FoundLink,
        SuggestionList,
        QuestionKind,
        QuizSource,
        WrittenQuiz,
        Turn,
        ConceptStat,
        read_document,
        find_concepts,
        find_links,
        suggest_links,
        write_quiz,
        grade_answer,
        tutor,
        write_report,
    }

    model ++> ui.shell { CourseInfo }
    svc ++> ui.shell { list_courses, create_course, rename_course, delete_course }
    model ++> ui.notes { NoteInfo, NoteDetail, Progress }
    svc ++> ui.notes {
        list_notes,
        add_text_note,
        add_file_note,
        process_note,
        get_note,
        delete_note,
    }

    ui.kit ++> ui.shell {
        initial_theme,
        error_text,
        pct,
        level_color,
        level_of,
        Spinner,
        ErrorBox,
        Empty,
    }
    ui.kit ++> ui.auth { error_text, ErrorBox }
    ui.kit ++> ui.notes { error_text, ago, Spinner, ErrorBox, Empty }
    ui.kit ++> ui.progress { error_text, pct, ago, Spinner, ErrorBox, Empty, MasteryBar }
    model ++> ui.progress { DayCount, SummaryInfo, SummaryResult, ProgressInfo }
    svc ++> ui.progress { progress, weekly_summary }
    model ++> ui.tutor { ChatTurn, ChatPiece, NoteRef, ConceptMap }
    svc ++> ui.tutor { chat_history, ask_tutor, clear_chat, concept_map }
    ui.kit ++> ui.tutor { error_text, now_seconds, Spinner, ErrorBox, RichText }
    model ++> ui.quiz { QuizStatus, QuizStart, QuestionView, GradeView, QuizResult }
    svc ++> ui.quiz { quiz_status, start_quiz, answer_question, finish_quiz }
    ui.kit ++> ui.quiz {
        error_text,
        pct,
        level_color,
        level_of,
        due_text,
        ago,
        Spinner,
        ErrorBox,
        Empty,
        MasteryBar,
    }
    model ++> ui.cmap {
        ConceptInfo,
        LinkInfo,
        ConceptMap,
        ConceptDetail,
        LinkSuggestion,
        SuggestResult,
    }
    svc ++> ui.cmap { concept_map, concept_detail, suggest_missing_links, accept_link }
    ui.kit ++> ui.cmap {
        error_text,
        pct,
        level_color,
        due_text,
        Spinner,
        ErrorBox,
        Empty,
        MasteryBar,
        LevelBadge,
    }
    ui.auth ++> ui.shell { AuthScreen }
    ui.notes ++> ui.shell { NotesTab }
    ui.cmap ++> ui.shell { MapTab }
    ui.quiz ++> ui.shell { QuizTab }
    ui.tutor ++> ui.shell { TutorTab }
    ui.progress ++> ui.shell { ProgressTab }
    ui.shell ++> pages.index | pages.course { Shell }
}
