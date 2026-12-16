graph layers {
    types;

    """The server: each student's graph of courses, notes and concepts, and what the language model is asked."""
    layer backend { svc.*; }

    """The page: the sign-in screen, the workspace and its tabs."""
    layer frontend { web | pages.index | ui.*; }
}

graph spaces {
    space api: native { svc.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    edge Shapes: types --> backend | frontend;
    edge Calls: backend --> frontend;

    types ++> svc.data { Citation, CourseInfo, NoteInfo, ConceptInfo }
    types ++> svc.courses { CourseInfo }
    types ++> svc.notes { NoteInfo, NoteText, ProcessStep }
    types ++> ui.shell { CourseInfo }
    types ++> ui.notes { NoteInfo, NoteText, ProcessStep }

    svc.data ++> svc.courses {
        Course,
        HasConcept,
        HasNote,
        HasQuiz,
        HasMsg,
        HasSummary,
        now,
        my_course,
        course_info,
    }
    svc.data ++> svc.notes {
        Note,
        HasNote,
        FromNote,
        now,
        my_course,
        my_note,
        note_info,
        course_notes,
        course_concepts,
        record_activity,
    }
    svc.ai ++> svc.notes { transcribe, extract_concepts, ConceptDraft, ai_problem }
    svc.ai ++> svc.concepts {
        find_links,
        suggest_links,
        Relation,
        ConceptBrief,
        ConceptDraft,
        LinkDraft,
        ai_problem,
    }
    svc.concepts ++> svc.notes { merge_drafts, link_new_concepts }
    svc.data ++> svc.concepts {
        Course,
        Note,
        Concept,
        Link,
        HasConcept,
        FromNote,
        now,
        concept_key,
        my_course,
        my_concept,
        concept_info,
        course_concepts,
        course_notes,
    }
    types ++> svc.concepts {
        ConceptMap,
        ConceptDetail,
        LinkedConcept,
        LinkInfo,
        LinkSuggestion,
        SuggestResult,
        NoteRef,
    }
    svc.concepts ++> ui.conceptmap {
        concept_map,
        concept_detail,
        suggest_missing_links,
        add_link,
        delete_link,
    }
    types ++> ui.conceptmap {
        ConceptMap,
        ConceptDetail,
        ConceptInfo,
        LinkSuggestion,
        SuggestResult,
    }
    ui.common ++> ui.conceptmap {
        Spinner,
        ErrorBox,
        EmptyState,
        MasteryBadge,
        mastery_color,
        mastery_level,
        pct,
        when_due,
        error_text,
    }
    ui.notes ++> ui.conceptmap { NoteViewer }
    ui.conceptmap ++> ui.shell { ConceptMapTab }

    svc.ai ++> svc.quiz { write_quiz, grade_answer, QuizSource, QuestionKind, ai_problem }
    svc.data ++> svc.quiz {
        Course,
        Concept,
        Quiz,
        QuizItem,
        HasQuiz,
        FromNote,
        now,
        concept_key,
        my_course,
        concept_info,
        course_concepts,
        record_activity,
    }
    types ++> svc.quiz {
        QuizView,
        QuizQuestion,
        GradeView,
        QuizResult,
        ConceptResult,
        QuizSummary,
        QuizOverview,
        ConceptInfo,
    }
    svc.quiz ++> ui.quiz { quiz_overview, start_quiz, answer_question, finish_quiz }
    types ++> ui.quiz { QuizOverview, QuizView, GradeView, QuizResult, ConceptInfo }
    ui.common ++> ui.quiz {
        Spinner,
        ErrorBox,
        EmptyState,
        MasteryBadge,
        mastery_color,
        mastery_level,
        pct,
        when_due,
        short_date,
        error_text,
    }
    ui.quiz ++> ui.shell { QuizTab }

    svc.ai ++> svc.tutor { tutor_reply, NoteSource, ChatLine, ConceptBrief, ai_problem }
    svc.data ++> svc.tutor {
        Course,
        Note,
        ChatMsg,
        HasMsg,
        now,
        concept_key,
        my_course,
        course_notes,
        course_concepts,
        record_activity,
    }
    types ++> svc.tutor { ChatTurn, ChatPiece, Citation }
    svc.tutor ++> ui.tutor { chat_history, clear_chat, ask_tutor }
    types ++> ui.tutor { ChatTurn, ChatPiece, Citation }
    ui.common ++> ui.tutor { Spinner, ErrorBox, EmptyState, error_text }
    ui.notes ++> ui.tutor { NoteViewer }
    ui.tutor ++> ui.shell { TutorTab }

    svc.ai ++> svc.progress { weekly_summary, ai_problem }
    svc.data ++> svc.progress {
        Course,
        Concept,
        Quiz,
        Summary,
        HasQuiz,
        HasSummary,
        now,
        profile,
        my_course,
        concept_info,
        course_concepts,
    }
    types ++> svc.progress { ProgressView, CourseProgress, DayCount, WeeklySummary, SummaryResult }

    svc.progress ++> ui.progress { progress, make_summary }
    types ++> ui.progress { ProgressView, CourseProgress, DayCount, WeeklySummary, SummaryResult }
    ui.common ++> ui.progress {
        Spinner,
        ErrorBox,
        EmptyState,
        MasteryBadge,
        mastery_color,
        mastery_level,
        pct,
        when_due,
        short_date,
        error_text,
    }
    ui.progress ++> ui.shell { ProgressTab }

    svc.courses ++> ui.shell { list_courses, create_course, rename_course, delete_course }
    svc.notes ++> ui.notes {
        add_note,
        add_text_note,
        list_notes,
        note_text,
        delete_note,
        process_note,
    }

    ui.common ++> pages.index { Spinner, saved_theme, apply_theme }
    ui.common ++> ui.auth { error_text }
    ui.common ++> ui.shell {
        Spinner,
        ErrorBox,
        EmptyState,
        mastery_color,
        pct,
        saved_theme,
        apply_theme,
        error_text,
    }
    ui.common ++> ui.notes { Spinner, ErrorBox, EmptyState, ProgressBar, short_date, error_text }
    ui.auth ++> pages.index { AuthScreen }
    ui.shell ++> pages.index { Shell }
    ui.notes ++> ui.shell { NotesTab }
}
