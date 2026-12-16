graph layers {
    layer shared { model; }
    layer data { store | ai; }
    layer service { courses | notes | concepts | quiz | tutor | progress; }
    layer ui { ui.*; }
    layer pages { web | pages.*; }
}

graph spaces {
    space api: native { store | ai | courses | notes | concepts | quiz | tutor | progress; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    edge Shared: shared --> data | service | ui | pages;
    edge Data: data --> service;
    edge Calls: service --> ui | pages;
    edge Ui: ui --> pages;

    model ++> store { StreakInfo }
    model ++> progress { StreakInfo, CourseProgress, WeeklySummary, DayStat }
    store ++> progress {
        ai_error,
        Course,
        Concept,
        Profile,
        HasQuiz,
        HasReport,
        WeeklyReport,
        find_course,
        my_courses,
        course_concepts,
        concept_info,
        course_info,
        weakness,
        streak_info,
        now,
        iso,
    }
    ai ++> progress { weekly_review, WeeklyReview, ConceptStat, QuizStat }
    model ++> ui.progress_tab { CourseProgress, WeeklySummary, DayStat }
    progress ++> ui.progress_tab { course_progress, weekly_summary }
    progress ++> pages.index { study_streak }
    ui.common ++> ui.progress_tab {
        Spinner,
        ErrorBox,
        EmptyState,
        Meter,
        mastery_color,
        mastery_label,
        pct,
        date_time,
    }
    ui.progress_tab ++> pages.course { ProgressTab }

    model ++> store { ChatTurn }
    model ++> tutor { ChatTurn, ChatPiece, Citation }
    store ++> tutor {
        ai_error,
        Course,
        Note,
        HasNote,
        HasChat,
        find_course,
        chat_log,
        chunk_text,
        course_concepts,
        clip,
        iso,
        now,
        mark_active_day,
    }
    ai ++> tutor { tutor_answer, Passage, DialogueTurn }
    model ++> ui.tutor_tab { ChatTurn, ChatPiece, Citation, ConceptInfo, NoteText }
    tutor ++> ui.tutor_tab { chat_history, clear_chat, ask_tutor }
    concepts ++> ui.tutor_tab { concept_map }
    notes ++> ui.tutor_tab { get_note }
    ui.common ++> ui.tutor_tab { Spinner, ErrorBox }
    ui.notes_tab ++> ui.tutor_tab { NoteViewer }
    ui.tutor_tab ++> pages.course { TutorTab }

    model ++> store { CourseInfo, NoteInfo, ConceptInfo, SourceRef, GradeResult }
    model ++> quiz {
        QuizState,
        QuestionView,
        GradeResult,
        QuizStart,
        QuizResult,
        ResultItem,
        QuizSummary,
        QuizHome,
        ConceptInfo,
    }
    store ++> quiz {
        ai_error,
        Course,
        Concept,
        QuizSession,
        QuizItem,
        HasQuiz,
        find_course,
        find_quiz,
        course_of_quiz,
        course_concepts,
        concept_info,
        concept_key,
        excerpt_for,
        review_concept,
        weakness,
        mark_active_day,
        now,
        iso,
    }
    ai ++> quiz { write_quiz, grade_answer, QuizSeed, DraftQuiz, Grade }
    model ++> ui.quiz_tab { QuizHome, QuizState, QuestionView, GradeResult, QuizResult }
    quiz ++> ui.quiz_tab { quiz_home, start_quiz, answer_question, finish_quiz, quiz_result }
    ui.common ++> ui.quiz_tab {
        Spinner,
        ErrorBox,
        EmptyState,
        mastery_color,
        mastery_label,
        pct,
        short_date,
        date_time,
        notify_courses,
    }
    ui.quiz_tab ++> pages.course { QuizTab }
    model ++> courses { CourseInfo }
    model ++> notes { NoteInfo, NoteText, Progress }
    model ++> concepts { ConceptMap, LinkInfo, LinkSuggestion, SuggestResult }

    store ++> courses { Course, my_courses, find_course, course_info, now }
    store ++> notes {
        ai_error,
        Note,
        Course,
        Concept,
        HasNote,
        HasConcept,
        FromNote,
        find_course,
        find_note,
        note_info,
        now,
        clip,
        mark_active_day,
        active_notes,
        course_of_note,
        course_concepts,
        chunk_text,
        concept_key,
        norm_difficulty,
        add_relation,
    }
    store ++> concepts {
        ai_error,
        Course,
        Concept,
        Relates,
        find_course,
        find_concept,
        course_of_concept,
        course_concepts,
        concept_info,
        concept_key,
        norm_relation,
        linked,
        add_relation,
        clip,
    }

    ai ++> notes { transcribe, extract_concepts, find_links, ConceptBatch, ExtractedConcept }
    ai ++> concepts { suggest_links, ConceptBrief, SuggestionBatch }

    model ++> ui.sidebar { CourseInfo }
    model ++> ui.notes_tab { NoteInfo, NoteText, Progress }
    model ++> ui.concept_map { ConceptMap, ConceptInfo, LinkInfo, LinkSuggestion, NoteText }
    model ++> pages.layout { CourseInfo }
    model ++> pages.index { CourseInfo, StreakInfo }
    model ++> pages.course { CourseInfo }

    courses ++> ui.sidebar { create_course }
    courses ++> pages.layout { list_courses }
    courses ++> pages.index { list_courses, create_course }
    courses ++> pages.course { get_course, rename_course, delete_course }
    notes ++> ui.notes_tab {
        add_note,
        add_text_note,
        list_notes,
        get_note,
        delete_note,
        process_note,
    }
    notes ++> ui.concept_map { get_note }
    concepts ++> ui.concept_map { concept_map, suggest_missing_links, add_link, delete_link }

    ui.common ++> ui.sidebar { notify_courses }
    ui.common ++> ui.notes_tab { Spinner, ErrorBox, EmptyState, short_date, notify_courses }
    ui.common ++> ui.concept_map {
        Spinner,
        ErrorBox,
        EmptyState,
        Meter,
        mastery_color,
        mastery_tone,
        mastery_label,
        pct,
        short_date,
    }
    ui.notes_tab ++> ui.concept_map { NoteViewer }
    ui.common ++> pages.layout { Spinner }
    ui.common ++> pages.index { Spinner, ErrorBox, EmptyState, Meter, pct, notify_courses }
    ui.common ++> pages.course { Spinner, ErrorBox, EmptyState, pct, notify_courses }
    ui.sidebar ++> pages.layout { Sidebar }
    ui.notes_tab ++> pages.course { NotesTab }
    ui.concept_map ++> pages.course { ConceptMapTab }
}
