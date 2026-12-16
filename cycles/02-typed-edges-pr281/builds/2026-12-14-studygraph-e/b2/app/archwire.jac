graph layers {
    """The server: courses, notes, concepts, quizzes, the tutor and the AI that reads the notes."""
    layer server { srv.*; }

    """The screens: the routed pages and the components they are drawn with."""
    layer screens { pages.* | ui.*; }

    model | web;
}

graph spaces {
    space api: native { srv.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    edge Serves: server --> screens;
    edge Shapes: model --> server | screens;

    model ++> srv.courses | pages.index | ui.shell | ui.course_screen { CourseView }
    model ++> srv.notes | ui.notes_tab { NoteView, ProgressStep }
    model ++> srv.concepts {
        ConceptView,
        LinkView,
        MapView,
        NoteRef,
        LinkedConcept,
        ConceptDetail,
        LinkSuggestion,
    }
    model ++> ui.map_tab { ConceptView, MapView, ConceptDetail, LinkSuggestion }
    model ++> srv.quiz {
        QuestionView,
        QuizView,
        QuizSummary,
        QuizOverview,
        MasteryChange,
        ReviewItem,
        QuizResult,
    }
    model ++> srv.tutor { ChatView, ChatPiece, NoteRef }
    model ++> ui.tutor_tab { ChatView, ChatPiece }
    model ++> srv.progress { CourseProgress, ConceptStatView, DayCount, ProgressView, SummaryView }
    model ++> ui.progress_tab { DayCount, ProgressView, SummaryView }
    model ++> ui.quiz_tab { QuestionView, QuizView, QuizOverview, QuizResult }

    srv.store ++> srv.courses { Course, now, my_course, HasNote, HasConcept, HasQuiz, Asks, HasMsg }
    srv.store ++> srv.notes { Note, Concept, now, my_course, note_of, HasNote, FromNote }
    srv.store ++> srv.concepts {
        Course,
        Note,
        Concept,
        now,
        my_course,
        concept_of,
        concept_key,
        level_of,
        HasConcept,
        FromNote,
        Relates,
    }
    srv.ai ++> srv.concepts {
        FoundConcept,
        FoundRelation,
        RelationKind,
        ConceptBrief,
        find_relations,
        suggest_missing_links,
        ai_reason,
    }
    srv.ai ++> srv.notes { extract_concepts, transcribe_notes, ai_reason }
    srv.ai ++> srv.progress { ConceptStat, weekly_summary, ai_reason }
    srv.store ++> srv.progress {
        Course,
        Concept,
        Quiz,
        now,
        my_course,
        level_of,
        HasConcept,
        HasQuiz,
        Asks,
    }
    srv.ai ++> srv.tutor { NoteChunk, ConceptBrief, tutor_answer, ai_reason }
    srv.store ++> srv.tutor { Course, ChatMsg, now, my_course, HasNote, HasConcept, HasMsg }
    srv.ai ++> srv.quiz { QuizSource, QuestionKind, write_quiz, grade_answer, ai_reason }
    srv.store ++> srv.quiz {
        Course,
        Concept,
        Quiz,
        Question,
        now,
        my_course,
        HasConcept,
        FromNote,
        HasQuiz,
        Asks,
        About,
    }
    srv.concepts ++> srv.notes { chunks_of, known_names, ingest_concepts, relate_note }
    srv.reader ++> srv.notes { pdf_text, text_of_bytes }

    srv.courses ++> pages.index { list_courses }
    srv.courses ++> ui.shell { list_courses, create_course }
    srv.courses ++> ui.course_screen { get_course, rename_course, delete_course }
    srv.concepts ++> ui.map_tab { concept_map, concept_detail, suggest_links, add_link }
    srv.notes ++> ui.notes_tab {
        list_notes,
        add_note,
        add_text_note,
        process_note,
        note_text,
        delete_note,
    }

    ui.common ++> pages.index { Spinner, ErrorBox, EmptyState, message_of, count }
    ui.common ++> ui.shell { Spinner, ErrorBox, message_of }
    ui.common ++> ui.course_screen { Spinner, ErrorBox, EmptyState, message_of, count }
    ui.common ++> ui.notes_tab { Spinner, ErrorBox, EmptyState, ago, message_of, count }
    ui.common ++> ui.auth { message_of }
    ui.auth ++> ui.shell { AuthScreen }
    ui.shell ++> pages.index | pages.course { Shell }
    ui.course_screen ++> pages.course { CourseScreen }
    ui.notes_tab ++> ui.course_screen { NotesTab }
    ui.map_tab ++> ui.course_screen { MapTab }
    ui.quiz_tab ++> ui.course_screen { QuizTab }
    ui.tutor_tab ++> ui.course_screen { TutorTab }
    ui.progress_tab ++> ui.course_screen { ProgressTab }
    srv.progress ++> ui.progress_tab { progress, get_weekly_summary, make_weekly_summary }
    ui.common ++> ui.progress_tab { Spinner, ErrorBox, message_of, count, EmptyState }
    srv.tutor ++> ui.tutor_tab { chat_history, clear_chat, ask_tutor }
    ui.common ++> ui.tutor_tab { Spinner, ErrorBox, EmptyState, message_of }
    srv.quiz ++> ui.quiz_tab {
        quiz_overview,
        get_active_quiz,
        start_quiz,
        answer_question,
        finish_quiz,
        abandon_quiz,
    }
    ui.common ++> ui.quiz_tab { Spinner, ErrorBox, EmptyState, message_of }
    ui.common ++> ui.map_tab { Spinner, ErrorBox, EmptyState, message_of, count }
}
