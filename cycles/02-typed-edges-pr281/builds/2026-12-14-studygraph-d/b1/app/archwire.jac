graph layers {
    model;

    """The server: each user's courses, notes, concepts, quizzes, tutor chat and progress, kept in their graph."""
    layer server { svc.*; }

    """The browser app: the site's entry, its pages and the parts the course workspace is drawn with."""
    layer site { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { svc.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    edge Types: model --> server | site;
    edge Api: server --> site;

    model ++> svc.store { CourseInfo, NoteInfo, ConceptInfo }
    model ++> svc.courses { CourseInfo, NoteInfo, NoteDetail, Progress }

    svc.store ++> svc.courses {
        Course,
        Note,
        Concept,
        FromNote,
        Quiz,
        Question,
        Chat,
        ChatEntry,
        Summary,
        now,
        my_course,
        course_note,
        notes_of,
        concepts_of,
        course_info,
        note_info,
    }
    svc.store ++> svc.ingest {
        Course,
        Note,
        Concept,
        FromNote,
        Relates,
        now,
        concept_key,
        concepts_of,
        today_activity,
    }
    svc.ai ++> svc.ingest {
        FoundConcept,
        RelationKind,
        ConceptBrief,
        extract_concepts,
        find_duplicates,
        find_relations,
        transcribe_pdf,
        transcribe_image,
        ai_reason,
    }
    svc.ingest ++> svc.courses { start_processing, is_running, settle_interrupted }

    model ++> svc.concepts {
        ConceptMap,
        ConceptDetail,
        LinkInfo,
        LinkedConcept,
        SourceNote,
        LinkSuggestion,
        SuggestReply,
    }
    svc.store ++> svc.concepts {
        Course,
        Concept,
        FromNote,
        Relates,
        my_course,
        course_concept,
        concepts_of,
        concept_info,
        concept_key,
        level_of,
    }
    svc.ai ++> svc.concepts { ConceptBrief, suggest_links, ai_reason }
    svc.ingest ++> svc.concepts { add_relation, relation_kind }

    model ++> svc.quiz {
        QuizView,
        QuizReply,
        QuestionView,
        MasteryChange,
        QuizSummary,
        ConceptInfo,
    }
    svc.store ++> svc.quiz {
        Course,
        Concept,
        FromNote,
        Quiz,
        Question,
        Tests,
        DAY,
        now,
        my_course,
        concepts_of,
        concept_info,
        concept_key,
        level_of,
        today_activity,
    }
    svc.ai ++> svc.quiz { Excerpt, QuizTarget, QuestionKind, write_quiz, grade_answer, ai_reason }

    model ++> svc.tutor { ChatEntryView, ChatPiece }
    svc.store ++> svc.tutor {
        Course,
        Concept,
        Chat,
        ChatEntry,
        now,
        my_course,
        notes_of,
        concepts_of,
        today_activity,
    }
    svc.ai ++> svc.tutor { Excerpt, ConceptBrief, tutor, ai_reason }

    model ++> svc.progress { Overview, CourseProgress, DayStat, QuizSummary, WeeklySummary }
    svc.store ++> svc.progress {
        Course, Concept, Quiz, Question, Summary, Activity, DAY, now, day_of, my_course, concepts_of,
        course_info, concept_info
    }
    svc.ai ++> svc.progress { WeekStats, ConceptStat, write_weekly, ai_reason }

    model ++> pages.layout { CourseInfo }
    model ++> pages.index { CourseInfo }
    model ++> ui.overview { Overview }
    model ++> ui.progress { CourseProgress, WeeklySummary }
    model ++> ui.charts { DayStat }
    svc.progress ++> ui.overview { overview }
    svc.progress ++> ui.progress { course_progress, weekly_summary, refresh_weekly_summary }
    ui.charts ++> ui.overview | ui.progress { QuizChart }
    ui.charts ++> ui.overview { StudyStrip }
    ui.common ++> ui.overview { Loading, ErrorBox, Meter, pct, level_of }
    model ++> pages.course.index { CourseInfo }
    model ++> ui.notes { NoteInfo, NoteDetail, Progress }

    svc.courses ++> pages.layout { list_courses, create_course }
    svc.courses ++> pages.index { list_courses, create_course }
    svc.courses ++> pages.course.index { get_course, update_course, delete_course }
    svc.courses ++> ui.notes {
        list_notes,
        get_note,
        add_text_note,
        upload_note,
        retry_note,
        delete_note,
        watch_note,
    }

    ui.common ++> pages.layout { Loading, ErrorBox, level_of }
    ui.common ++> pages.index {
        Loading,
        ErrorBox,
        EmptyState,
        Meter,
        LevelPill,
        level_of,
        courses_changed,
        plural,
    }
    ui.common ++> pages.course.index {
        Loading,
        ErrorBox,
        LevelPill,
        Modal,
        level_of,
        courses_changed,
        plural,
    }
    ui.common ++> ui.notes {
        Spinner,
        Loading,
        ErrorBox,
        EmptyState,
        Meter,
        Modal,
        fmt_ago,
        fmt_date,
        courses_changed,
    }
    ui.common ++> ui.progress {
        Loading, ErrorBox, EmptyState, Meter, pct, level_of, fmt_date, fmt_due, fmt_ago
    }
    ui.common ++> ui.tutor { Spinner, Loading, ErrorBox }
    model ++> ui.tutor { ChatEntryView, ChatPiece }
    svc.tutor ++> ui.tutor { chat_history, ask_tutor, clear_chat }
    ui.common ++> ui.quiz {
        Spinner,
        Loading,
        ErrorBox,
        EmptyState,
        Meter,
        LevelPill,
        pct,
        level_of,
        fmt_date,
        fmt_due,
        courses_changed,
    }
    model ++> ui.quiz { QuizView, QuizSummary, CourseInfo }
    svc.quiz ++> ui.quiz {
        active_quiz,
        start_quiz,
        answer_question,
        get_quiz,
        abandon_quiz,
        quiz_history,
    }
    svc.courses ++> ui.quiz { get_course }
    ui.common ++> ui.conceptmap {
        Spinner,
        Loading,
        ErrorBox,
        EmptyState,
        Meter,
        LevelPill,
        Modal,
        pct,
        fmt_due,
    }
    model ++> ui.conceptmap { ConceptMap, ConceptInfo, ConceptDetail, LinkInfo, LinkSuggestion }
    svc.concepts ++> ui.conceptmap { concept_map, concept_detail, suggest_missing_links, add_link }
    ui.notes ++> ui.conceptmap { NoteViewer }
    ui.auth ++> pages.layout { AuthScreen }
    ui.overview ++> pages.index { StudyOverview }
    ui.notes ++> pages.course.index { NotesTab }
    ui.conceptmap ++> pages.course.index { ConceptMapTab }
    ui.quiz ++> pages.course.index { QuizTab }
    ui.tutor ++> pages.course.index { TutorTab }
    ui.progress ++> pages.course.index { ProgressTab }
}
