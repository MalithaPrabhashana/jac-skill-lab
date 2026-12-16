graph layers {
    """What the server stands on: the shared shapes, the kept graph, and the language model's functions."""
    layer core { model | store | ai; }
    """The endpoints a signed-in student calls, one module for each part of the app."""
    layer endpoints { courses | notes | concepts | quiz | tutor | progress; }
    """What the student sees: the entry, the page, and the components of each tab."""
    layer screens { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { store | ai | courses | notes | concepts | quiz | tutor | progress; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    edge Base: core --> endpoints | screens;
    edge Calls: endpoints --> screens;

    model ++> store { NoteInfo, CourseInfo, ConceptInfo, ChatEntry }
    model ++> courses { CourseInfo }
    model ++> notes { NoteInfo, NoteDetail, NoteRef, Progress }
    store ++> courses { Course, my_courses, course_info, find_course, new_id, now, purge_course }
    store ++> notes {
        Course,
        Note,
        Concept,
        Relates,
        HasConcept,
        HasNote,
        FromNote,
        find_course,
        find_note,
        course_notes,
        course_concepts,
        concept_notes,
        note_concepts,
        note_info,
        new_id,
        now,
        concept_key,
        log_activity,
    }
    ai ++> notes {
        explain,
        NewConcept,
        ConceptBrief,
        Relation,
        read_notes,
        extract_concepts,
        relate_concepts,
    }

    model ++> pages.index { CourseInfo }
    model ++> ui.sidebar { CourseInfo }
    model ++> ui.notes_tab { CourseInfo, NoteInfo, NoteDetail, Progress }
    courses ++> pages.index { list_courses, create_course, rename_course, delete_course }
    notes ++> ui.notes_tab {
        list_notes,
        get_note,
        upload_note,
        add_text_note,
        process_note,
        delete_note,
    }
    ui.common ++> pages.index { Spinner, ErrorBox, Empty, error_text }
    ui.common ++> ui.sidebar { mastery_color }
    ui.common ++> ui.notes_tab { Spinner, ErrorBox, Empty, error_text, fmt_date }
    ui.auth ++> pages.index { AuthScreen }
    ui.sidebar ++> pages.index { Sidebar }
    ui.notes_tab ++> pages.index { NotesTab }
    model ++> concepts {
        LinkInfo,
        GraphView,
        LinkedConcept,
        ConceptDetail,
        NoteRef,
        LinkSuggestion,
    }
    store ++> concepts {
        Concept,
        Relates,
        find_course,
        find_concept,
        course_concepts,
        concept_notes,
        concept_info,
        concept_key,
    }
    ai ++> concepts { explain, ConceptBrief, suggest_links }
    notes ++> concepts { relation_text }
    model ++> ui.map_tab {
        CourseInfo,
        ConceptInfo,
        LinkInfo,
        GraphView,
        ConceptDetail,
        LinkSuggestion,
    }
    concepts ++> ui.map_tab {
        SuggestResult,
        get_graph,
        get_concept,
        suggest_missing_links,
        accept_link,
    }
    ui.common ++> ui.map_tab {
        Spinner,
        ErrorBox,
        Empty,
        error_text,
        mastery_color,
        mastery_band,
        pct,
        fmt_due,
    }
    ui.map_tab ++> pages.index { MapTab }
    model ++> quiz { QuestionView, QuizView, ResultItem, QuizResult }
    store ++> quiz {
        Course,
        Concept,
        Quiz,
        QuizItem,
        HasQuiz,
        find_course,
        course_concepts,
        concept_notes,
        course_quizzes,
        concept_info,
        concept_key,
        new_id,
        now,
        log_activity,
        DAY,
    }
    ai ++> quiz { explain, QuizConcept, QuestionKind, write_questions, grade_answer }
    model ++> ui.quiz_tab { CourseInfo, QuizView, QuestionView, QuizResult }
    quiz ++> ui.quiz_tab {
        QuizStart,
        AnswerOutcome,
        get_active_quiz,
        start_quiz,
        answer_question,
        finish_quiz,
    }
    ui.common ++> ui.quiz_tab {
        Spinner,
        ErrorBox,
        Empty,
        error_text,
        mastery_color,
        mastery_band,
        pct,
        fmt_due,
    }
    ui.quiz_tab ++> pages.index { QuizTab }
    model ++> tutor { ChatEntry, ChatPiece, NoteRef }
    store ++> tutor {
        Course,
        Note,
        Concept,
        find_course,
        course_notes,
        course_concepts,
        course_chat,
        now,
        log_activity,
    }
    ai ++> tutor { explain, ConceptBrief, Excerpt, Turn, tutor_answer }
    model ++> ui.tutor_tab { CourseInfo, ChatEntry, ChatPiece, NoteRef }
    tutor ++> ui.tutor_tab { chat_history, clear_chat, ask_tutor }
    ui.common ++> ui.tutor_tab { Spinner, ErrorBox, Empty, error_text }
    ui.tutor_tab ++> pages.index { TutorTab }
    model ++> progress { CourseMastery, DayCount, WeeklySummaryView, Dashboard }
    store ++> progress {
        Course,
        Concept,
        Summary,
        HasSummary,
        find_course,
        my_courses,
        course_concepts,
        course_quizzes,
        course_summary,
        concept_info,
        average_mastery,
        band,
        my_activity,
        now,
        DAY,
    }
    ai ++> progress { explain, ConceptStat, StudyStats, weekly_summary }
    model ++> ui.progress_tab { CourseInfo, DayCount, CourseMastery, Dashboard }
    progress ++> ui.progress_tab { SummaryResult, dashboard, generate_summary }
    ui.common ++> ui.progress_tab {
        Spinner,
        ErrorBox,
        Empty,
        error_text,
        mastery_color,
        pct,
        fmt_due,
        fmt_when,
    }
    ui.progress_tab ++> pages.index { ProgressTab }
}
