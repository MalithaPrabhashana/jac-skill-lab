graph layers {
    """The server: each student's courses, notes, concepts, quizzes, tutor chat and progress, kept in their graph."""
    layer server { server.*; }

    """The pages and components the browser shows."""
    layer client { pages.* | ui.*; }

    types;
}

graph spaces {
    space api: native { server.*; }
    space site: browser { entry ui.app; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    edge Api: server --> client;
    edge Shared: types --> server | client;

    types ++> server.store { ConceptNode, NoteInfo, CourseInfo, ChatTurn }
    types ++> server.courses { CourseInfo }
    types ++> server.notes { NoteInfo, NoteDetail, Step }

    server.store ++> server.courses {
        Course,
        my_course,
        course_info,
        now_stamp,
        HasQuiz,
        Asks,
        HasConcept,
        HasNote,
        HasChat,
        HasReport,
    }
    server.store ++> server.notes {
        Note,
        HasNote,
        FromNote,
        my_course,
        find_note,
        course_notes,
        note_info,
        now_stamp,
        touch_activity,
    }
    server.ai ++> server.notes {
        read_document,
        friendly_error,
        extract_concepts,
        find_links,
        FoundConcept,
    }
    server.ai ++> server.knowledge { FoundConcept, FoundLink, LinkKind, Brief, match_duplicates }
    server.ai ++> server.concepts { suggest_links, friendly_error }
    server.store ++> server.knowledge {
        Course,
        Note,
        Concept,
        HasConcept,
        FromNote,
        Link,
        norm_name,
        today,
        now_stamp,
        find_concept,
    }
    server.store ++> server.concepts {
        my_course,
        find_concept,
        course_concepts,
        concept_node,
        Link,
        FromNote,
    }
    server.knowledge ++> server.notes { split_parts, find_aliases, merge_found, briefs, save_links }
    server.knowledge ++> server.concepts { briefs, valid_links, link_pairs }
    types ++> server.knowledge { LinkSuggestion }
    types ++> server.concepts {
        ConceptMap,
        ConceptLink,
        ConceptDetail,
        LinkedConcept,
        NoteRef,
        Suggestions,
    }

    server.store ++> server.quiz {
        Course,
        Concept,
        Quiz,
        Question,
        HasQuiz,
        Asks,
        Tests,
        HasConcept,
        my_course,
        is_due,
        today,
        now_stamp,
        touch_activity,
        review,
    }
    server.knowledge ++> server.quiz { excerpt_for }
    server.ai ++> server.quiz {
        write_quiz,
        grade_answer,
        StudyConcept,
        QuestionKind,
        friendly_error,
    }
    types ++> server.quiz {
        QuizQuestion,
        QuizView,
        QuizStart,
        AnswerResult,
        ReviewItem,
        QuizResult,
    }

    types ++> ui.quiz { QuizView, QuizStart, AnswerResult, QuizResult, CourseInfo }
    server.quiz ++> ui.quiz {
        current_quiz,
        start_quiz,
        answer_question,
        finish_quiz,
        quiz_result,
        quiz_history,
        discard_quiz,
    }
    server.courses ++> ui.quiz { get_course }
    ui.common ++> ui.quiz {
        Spinner,
        ErrorBox,
        EmptyState,
        pct,
        nice_date,
        mastery_level,
        level_color,
    }
    ui.quiz ++> pages.course { QuizTab }

    server.store ++> server.tutor {
        Course,
        Note,
        Chat,
        HasChat,
        my_course,
        course_notes,
        course_concepts,
        now_stamp,
        touch_activity,
    }
    server.ai ++> server.tutor { tutor_reply, friendly_error }
    types ++> server.tutor { ChatTurn, ChatPiece, NoteRef }
    types ++> ui.tutor { ChatTurn, ChatPiece, ConceptMap, ConceptNode }
    server.tutor ++> ui.tutor { chat_history, ask_tutor, clear_chat }
    server.concepts ++> ui.tutor { concept_map }
    ui.common ++> ui.tutor { Spinner, ErrorBox }
    ui.tutor ++> pages.course { TutorTab }

    server.store ++> server.progress {
        Course,
        Concept,
        Quiz,
        Report,
        HasQuiz,
        Asks,
        Tests,
        HasConcept,
        HasReport,
        my_course,
        active_days,
        today,
        now_stamp,
        concept_node,
        course_info,
    }
    server.ai ++> server.progress { weekly_summary, friendly_error }
    types ++> server.progress { DayStat, WeeklySummary, SummaryResult, ProgressView }

    types ++> ui.progress { DayStat, SummaryResult, ProgressView }
    server.progress ++> ui.progress { progress, write_summary }
    ui.common ++> ui.progress {
        Spinner,
        ErrorBox,
        EmptyState,
        pct,
        nice_date,
        mastery_level,
        level_color,
        level_label,
    }
    ui.progress ++> pages.course { ProgressTab }

    types ++> pages.index { CourseInfo }
    types ++> pages.course { CourseInfo }
    types ++> ui.shell { CourseInfo }
    types ++> ui.notes { NoteInfo, NoteDetail, Step }

    server.courses ++> pages.index { list_courses }
    server.courses ++> pages.course { get_course, rename_course, delete_course }
    server.courses ++> ui.shell { list_courses, add_course }
    server.notes ++> ui.notes {
        list_notes,
        upload_note,
        add_text_note,
        process_note,
        note_detail,
        delete_note,
    }

    ui.common ++> ui.app { apply_theme, saved_theme }
    ui.common ++> ui.shell { Spinner, ThemeToggle, level_color, mastery_level }
    ui.common ++> ui.notes { Spinner, ErrorBox, EmptyState, nice_date }
    ui.common ++> pages.index { Spinner, ErrorBox, EmptyState }
    ui.common ++> pages.course { Spinner, ErrorBox, EmptyState, pct }
    ui.auth ++> pages.index { AuthScreen }
    ui.shell ++> pages.index { Shell, NewCourseForm }
    ui.shell ++> pages.course { Shell }
    ui.notes ++> pages.course { NotesTab }
    ui.conceptmap ++> pages.course { ConceptMapTab }
    types ++> ui.conceptmap {
        ConceptMap,
        ConceptDetail,
        ConceptNode,
        LinkedConcept,
        LinkSuggestion,
        Suggestions,
    }
    server.concepts ++> ui.conceptmap {
        concept_map,
        concept_detail,
        suggest_missing_links,
        add_link,
        remove_link,
    }
    ui.common ++> ui.conceptmap {
        Spinner,
        ErrorBox,
        EmptyState,
        mastery_level,
        level_color,
        level_label,
        level_badge,
        pct,
        nice_date,
    }
}
