graph layers {
    views;

    """The server: what each student keeps, what the model is asked, and the endpoints the pages call."""
    layer server { store | brain | library | conceptmap | quizzes | tutor | progress; }

    """The site: the pages a student sees in the browser and the parts they are drawn with."""
    layer front { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { store | brain | library | conceptmap | quizzes | tutor | progress; }
    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    edge Shapes: views --> server | front;
    edge Calls: server --> front;

    store ++> library {
        Course,
        Note,
        Holds,
        now,
        mark_active,
        my_courses,
        my_course,
        notes_of,
        course_note,
    }
    brain ++> library { read_document }
    store ++> library { concepts_of, course_mastery, Teaches }
    conceptmap ++> library { extract_from, merge_extraction }
    store ++> conceptmap {
        Course,
        Note,
        Concept,
        Covers,
        Teaches,
        Relates,
        now,
        my_course,
        concepts_of,
        course_concept,
        concept_by_key,
        concept_key,
    }
    brain ++> conceptmap {
        Extraction,
        FoundConcept,
        FoundLink,
        LinkKind,
        Difficulty,
        ConceptBrief,
        extract_concepts,
        suggest_links,
    }
    quizzes ++> library { forget_quizzes }
    store ++> quizzes {
        Course,
        Concept,
        QuizRun,
        QuizItem,
        Took,
        Asks,
        Tests,
        Teaches,
        now,
        mark_active,
        my_course,
        concepts_of,
        concept_key,
    }
    brain ++> quizzes { StudyConcept, QuestionKind, write_quiz, grade_answer }
    views ++> quizzes { QuestionView, QuizView, QuizOverview, ResultRow, ReviewItem, QuizResult }
    tutor ++> library { forget_chat }
    progress ++> library { forget_digest }
    store ++> progress {
        Course,
        Concept,
        QuizRun,
        Digest,
        Took,
        Said,
        Sums,
        now,
        profile,
        my_courses,
        my_course,
        concepts_of,
        course_mastery,
    }
    brain ++> progress { ConceptRecord, WeekFacts, weekly_summary }
    views ++> progress { ConceptStat, DayStat, CourseStat, ProgressView, DigestView }
    store ++> tutor { Course, ChatTurn, Said, now, mark_active, my_course, notes_of, concepts_of }
    brain ++> tutor { Passage, Turn, tutor_reply }
    views ++> tutor { ChatTurnView, ChatPiece }
    views ++> conceptmap { ConceptNode, NoteRef, LinkView, ConceptMap, LinkSuggestion }
    views ++> library { CourseView, NoteView, NoteBody, Progress }

    views ++> pages.layout | pages.index | ui.sidebar | ui.course_screen { CourseView }
    views ++> ui.notes_tab { NoteView, NoteBody, Progress }

    library ++> pages.layout { list_courses }
    library ++> pages.index { list_courses, create_course }
    library ++> ui.sidebar { create_course }
    library ++> ui.course_screen { get_course, rename_course, delete_course }
    library ++> ui.notes_tab {
        list_notes,
        add_note,
        add_text_note,
        process_note,
        read_note,
        delete_note,
    }

    ui.auth ++> pages.layout { AuthScreen }
    ui.sidebar ++> pages.layout { Sidebar }
    ui.sidebar ++> pages.index { course_color }
    ui.common ++> pages.index { Spinner, ErrorBox, EmptyState, pct, announce }
    ui.common ++> ui.course_screen { Spinner, ErrorBox, pct, announce }
    ui.common ++> ui.notes_tab { Spinner, ErrorBox, EmptyState, when, announce }
    ui.common ++> ui.tutor_tab { Spinner, ErrorBox, EmptyState }
    ui.common ++> ui.progress_tab {
        Spinner,
        ErrorBox,
        EmptyState,
        mastery_color,
        mastery_label,
        pct,
        when,
    }
    views ++> ui.progress_tab { ProgressView, DigestView, DayStat }
    progress ++> ui.progress_tab { course_progress, saved_summary, write_summary }
    views ++> ui.tutor_tab { ChatTurnView }
    tutor ++> ui.tutor_tab { chat_history, ask_tutor, clear_chat }
    ui.common ++> ui.quiz_tab {
        Spinner,
        ErrorBox,
        EmptyState,
        mastery_color,
        mastery_label,
        pct,
        when,
        announce,
    }
    views ++> ui.quiz_tab { QuizOverview, QuizView, QuestionView, QuizResult }
    quizzes ++> ui.quiz_tab {
        quiz_overview,
        start_quiz,
        answer_question,
        finish_quiz,
        abandon_quiz,
    }
    ui.common ++> ui.map_tab {
        Spinner,
        ErrorBox,
        EmptyState,
        mastery_color,
        mastery_label,
        pct,
        when,
    }
    views ++> ui.map_tab { ConceptMap, ConceptNode, LinkSuggestion }
    conceptmap ++> ui.map_tab { concept_map, suggest_missing_links, add_link, remove_link }
    ui.course_screen ++> pages.course { CourseScreen }
    ui.notes_tab ++> ui.course_screen { NotesTab }
    ui.map_tab ++> ui.course_screen { MapTab }
    ui.quiz_tab ++> ui.course_screen { QuizTab }
    ui.tutor_tab ++> ui.course_screen { TutorTab }
    ui.progress_tab ++> ui.course_screen { ProgressTab }
}
