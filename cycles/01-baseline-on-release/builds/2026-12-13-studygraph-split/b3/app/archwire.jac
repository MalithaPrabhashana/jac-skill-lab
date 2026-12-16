graph layers {
    layer shared { types; }
    layer service { svc | ai; }
    layer ui { ui.*; }
    layer pages { web | pages.*; }
}

graph spaces {
    space api: native { svc | ai; }
    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    edge Shared: shared --> service | ui | pages;
    edge Calls: service --> ui | pages;
    edge Ui: ui --> pages;

    types ++> svc {
        CourseInfo,
        NoteInfo,
        NoteDetail,
        Progress,
        NoteRef,
        ConceptInfo,
        LinkInfo,
        ConceptMap,
        LinkedConcept,
        ConceptDetail,
        LinkSuggestion,
        QuestionView,
        QuizView,
        QuizSummary,
        QuizHome,
        ConceptResult,
        QuizResult,
        ChatMsg,
        ChatPiece,
        DayCount,
        CourseMastery,
        WeeklySummary,
        ProgressReport,
    }
    ai ++> svc {
        transcribe,
        extract_concepts,
        find_links,
        suggest_missing,
        ConceptBrief,
        write_quiz,
        grade_answer,
        QuizSource,
        QuestionKind,
        DraftQuestion,
        tutor_reply,
        NoteChunk,
        Turn,
        write_weekly_summary,
        ConceptStat,
        WeekStats,
    }

    types ++> pages.layout { CourseInfo }
    svc ++> pages.layout { list_courses, create_course }
    ui.auth ++> pages.layout { AuthScreen }

    types ++> pages.index { CourseInfo }
    svc ++> pages.index { list_courses, create_course }
    ui.common ++> pages.index { Spinner, ErrorBox, EmptyState, pct, emit_courses_changed }

    types ++> pages.course { CourseInfo }
    svc ++> pages.course { get_course, rename_course, delete_course }
    ui.common ++> pages.course { Spinner, ErrorBox, EmptyState, emit_courses_changed }
    ui.notes_tab ++> pages.course { NotesTab }
    ui.map_tab ++> pages.course { MapTab }
    ui.quiz_tab ++> pages.course { QuizTab }
    ui.tutor_tab ++> pages.course { TutorTab }
    ui.progress_tab ++> pages.course { ProgressTab }

    types ++> ui.progress_tab { DayCount, ProgressReport, WeeklySummary }
    svc ++> ui.progress_tab { progress, weekly_summary }
    ui.common ++> ui.progress_tab {
        Spinner,
        ErrorBox,
        EmptyState,
        mastery_level,
        mastery_color,
        pct,
    }

    types ++> ui.tutor_tab { ChatMsg, ChatPiece }
    svc ++> ui.tutor_tab { chat_history, ask_tutor, clear_chat, concept_map }
    ui.common ++> ui.tutor_tab { Spinner, ErrorBox }

    types ++> ui.quiz_tab { QuizHome, QuizView, QuizResult }
    svc ++> ui.quiz_tab {
        quiz_home,
        start_quiz,
        answer_question,
        finish_quiz,
        quiz_result,
        abandon_quiz,
    }
    ui.common ++> ui.quiz_tab {
        Spinner,
        ErrorBox,
        EmptyState,
        ProgressBar,
        mastery_level,
        mastery_color,
        pct,
    }

    types ++> ui.map_tab { ConceptMap, ConceptDetail, LinkSuggestion, LinkedConcept }
    svc ++> ui.map_tab { concept_map, concept_detail, suggest_links, add_link, delete_link }
    ui.common ++> ui.map_tab { Spinner, ErrorBox, EmptyState, mastery_level, mastery_color, pct }

    types ++> ui.notes_tab { NoteInfo, NoteDetail, Progress }
    svc ++> ui.notes_tab {
        list_notes,
        get_note,
        upload_note,
        add_text_note,
        delete_note,
        process_note,
    }
    ui.common ++> ui.notes_tab { Spinner, ErrorBox, EmptyState, ProgressBar, emit_courses_changed }
}
