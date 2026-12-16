graph layers {
    model | web;

    """The server: courses, notes, concepts, quizzes, the tutor and progress, and what it asks the model."""
    layer backend { server.*; }

    """The pages a student sees, and the components they are built from."""
    layer site { pages.* | ui.*; }
}

graph spaces {
    space api: native { server.*; }
    space front: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve front; }
}

graph import {
    edge Shapes: model --> backend | site;
    edge Calls: backend --> site;

    model ++> server.store { CourseInfo, NoteInfo, ConceptInfo, NoteRef, LinkInfo }
    model ++> server.courses { CourseInfo, NoteInfo, NoteDetail }
    model ++> server.concepts { Progress, ConceptGraph, LinkInfo, LinkSuggestion }
    model ++> ui.shell | pages.index { CourseInfo }
    model ++> ui.notes { NoteInfo, NoteDetail, Progress }
    server.store ++> server.courses {
        Course,
        Note,
        Covers,
        owned_course,
        owned_note,
        course_info,
        note_info,
        clean_name,
        course_notes,
        course_concepts,
        prune_orphans,
    }
    server.store ++> server.concepts {
        Course,
        Note,
        Concept,
        Covers,
        Relation,
        owned_course,
        owned_note,
        owned_concept,
        course_concepts,
        course_links,
        concept_key,
        concept_info,
        link_info,
        prune_orphans,
    }
    server.ai ++> server.concepts {
        read_document,
        extract_concepts,
        link_concepts,
        suggest_links,
        FoundConcepts,
        FoundLinks,
        ConceptBrief,
        ai_problem,
    }
    model ++> server.quiz {
        QuestionView,
        QuizView,
        QuizStatus,
        ReviewItem,
        QuizResult,
        QuizSummary,
    }
    server.store ++> server.quiz {
        Course,
        Concept,
        Covers,
        QuizItem,
        QuizSession,
        owned_course,
        course_concepts,
        concept_key,
        mastery_band,
    }
    server.ai ++> server.quiz { QuizSource, QuestionKind, write_quiz, grade_answer, ai_problem }
    model ++> server.tutor { NoteRef, ChatMessage, ChatPiece }
    server.store ++> server.tutor {
        Course,
        Note,
        ChatLog,
        ChatTurn,
        owned_course,
        course_notes,
        course_concepts,
    }
    server.ai ++> server.tutor { Passage, PastTurn, ConceptBrief, tutor_reply, ai_problem }
    model ++> server.progress { CourseStanding, DayCount, WeeklySummary, ProgressView, ConceptInfo }
    server.store ++> server.progress {
        Course,
        Concept,
        QuizSession,
        ChatLog,
        WeeklyReport,
        owned_course,
        course_notes,
        course_concepts,
        course_mastery,
        mastery_band,
        concept_info,
    }
    server.ai ++> server.progress { ConceptStanding, WeekActivity, weekly_summary, ai_problem }
    server.courses ++> ui.shell { list_courses, create_course, rename_course, delete_course }
    server.courses ++> pages.index { list_courses }
    server.courses ++> ui.notes { list_notes, get_note, add_text_note, upload_note, delete_note }
    server.concepts ++> ui.notes { process_note }
    server.concepts ++> ui.conceptmap { get_graph, suggest_missing_links, add_link, remove_link }
    model ++> ui.conceptmap { ConceptGraph, ConceptInfo, LinkSuggestion }
    ui.conceptmap ++> pages.course { ConceptMapTab }
    server.quiz ++> ui.quiz {
        quiz_status,
        start_quiz,
        abandon_quiz,
        answer_question,
        skip_question,
        finish_quiz,
        quiz_history,
    }
    model ++> ui.quiz { QuestionView, QuizView, QuizStatus, ReviewItem, QuizResult, QuizSummary }
    ui.quiz ++> pages.course { QuizTab }
    server.tutor ++> ui.tutor { chat_history, clear_chat, ask_tutor }
    server.concepts ++> ui.tutor { get_graph }
    model ++> ui.tutor { ChatMessage, ChatPiece, NoteRef, ConceptGraph, ConceptInfo }
    ui.tutor ++> pages.course { TutorTab }
    server.progress ++> ui.progress { get_progress, write_weekly_summary }
    model ++> ui.progress { CourseStanding, DayCount, WeeklySummary, ProgressView }
    ui.progress ++> pages.course { ProgressTab }
    ui.common ++> [
        ui.shell { Spinner, ErrorBox, error_text, current_theme, apply_theme },
        ui.auth { Spinner, ErrorBox },
        ui.notes { Spinner, ErrorBox, EmptyState, error_text, fmt_date, announce_change },
        pages.index { Spinner, ErrorBox, EmptyState, error_text, current_theme, apply_theme },
        pages.course { Spinner, EmptyState },
        ui.conceptmap { Spinner, ErrorBox, EmptyState, error_text, fmt_date },
        ui.quiz { Spinner, ErrorBox, EmptyState, error_text, fmt_when, announce_change },
        ui.tutor { Spinner, ErrorBox, EmptyState, error_text },
        ui.progress { Spinner, ErrorBox, EmptyState, error_text, fmt_when },
    ]
    ui.auth ++> pages.index { AuthForm }
    ui.shell ++> pages.index | pages.course { Shell }
    ui.notes ++> pages.course { NotesTab }
}
