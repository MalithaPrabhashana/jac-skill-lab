graph layers {
    model;

    """The server: the kept graph, the model's prompts, and the endpoints the pages call."""
    layer server { svc.*; }

    """The site: the entry, its pages and the components they are drawn with."""
    layer site { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { svc.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    edge Shapes: model --> server | site;
    edge Calls: server --> site;

    model ++> svc.data { CourseView, NoteView }
    model ++> svc.courses { CourseView, NoteView, NoteDetail, Step }
    svc.data ++> svc.courses {
        Course,
        Note,
        HasNote,
        HasConcept,
        FromNote,
        now,
        my_courses,
        my_course,
        course_note,
        course_view,
        note_view,
    }
    svc.ai ++> svc.courses { transcribe }
    svc.concepts ++> svc.courses { ingest_concepts, link_concepts }
    model ++> svc.concepts {
        ConceptView,
        LinkView,
        ConceptMap,
        LinkedConcept,
        SourceNote,
        ConceptDetail,
    }
    svc.data ++> svc.concepts {
        Course,
        Note,
        Concept,
        HasConcept,
        FromNote,
        Relates,
        now,
        my_course,
        course_concept,
    }
    model ++> svc.quiz { AnswerResult, QuestionView, QuizView, QuizResult, QuizSummary, QuizHome }
    svc.data ++> svc.quiz {
        Course,
        Concept,
        Quiz,
        QuizItem,
        HasConcept,
        HasQuiz,
        FromNote,
        now,
        my_course,
        mark_studied,
    }
    svc.concepts ++> svc.quiz { concept_view }
    svc.ai ++> svc.quiz { write_quiz, grade_answer, QuizMaterial, QuestionKind }
    model ++> svc.tutor { ChatTurnView, ChatPiece, TutorHome }
    svc.data ++> svc.tutor {
        Course,
        Note,
        Concept,
        Relates,
        Chat,
        ChatTurn,
        HasNote,
        HasConcept,
        HasChat,
        FromNote,
        now,
        my_course,
        mark_studied,
    }
    svc.ai ++> svc.tutor { tutor, Source, PastTurn }
    model ++> svc.progress { DayStat, SummaryView, ProgressView, OverviewView }
    svc.data ++> svc.progress {
        Course,
        Concept,
        Quiz,
        HasConcept,
        HasQuiz,
        now,
        my_course,
        my_courses,
        profile,
        course_view,
    }
    svc.concepts ++> svc.progress { concept_view }
    svc.ai ++> svc.progress { summarize_week, ConceptStat }
    svc.ai ++> svc.concepts {
        extract_concepts,
        find_links,
        suggest_links,
        ConceptBrief,
        FoundLink,
        LinkKind,
    }

    model ++> [
        ui.shell { CourseView },
        pages.index { CourseView },
        pages.course { CourseView },
        ui.notes { NoteView, NoteDetail, Step },
        ui.conceptmap { ConceptView, LinkView, ConceptMap, ConceptDetail },
        ui.quiz { AnswerResult, QuizView, QuizResult, QuizHome },
        ui.tutor { ChatTurnView, ChatPiece, TutorHome },
    ]
    svc.courses ++> [
        ui.shell { list_courses, create_course },
        pages.course { get_course, rename_course, delete_course },
        ui.notes { list_notes, add_note, process_note, delete_note, get_note },
    ]
    svc.tutor ++> ui.tutor { tutor_home, clear_chat, ask_tutor }
    svc.quiz ++> ui.quiz { quiz_home, start_quiz, answer_question, skip_question, finish_quiz }
    svc.concepts ++> ui.conceptmap {
        concept_map,
        concept_detail,
        suggest_missing_links,
        accept_link,
    }
    ui.common ++> [
        ui.shell { Spinner, ErrorBox, error_text, mastery_level, current_theme, apply_theme },
        pages.login { ErrorBox, error_text, apply_theme, current_theme },
        pages.index { Spinner, ErrorBox, EmptyState, error_text, mastery_level, percent },
        pages.course { ErrorBox, error_text, percent },
        ui.notes { Spinner, ErrorBox, EmptyState, error_text },
        ui.conceptmap {
            Spinner,
            ErrorBox,
            EmptyState,
            error_text,
            mastery_level,
            level_label,
            percent,
        },
        ui.quiz { Spinner, ErrorBox, EmptyState, error_text, mastery_level, percent },
        ui.tutor { Spinner, ErrorBox, EmptyState, error_text },
    ]
    ui.conceptmap ++> pages.course { ConceptMapTab }
    ui.quiz ++> pages.course { QuizTab }
    ui.progress ++> pages.course { ProgressTab }
    model ++> ui.progress { ProgressView, SummaryView, ConceptView }
    model ++> ui.charts { DayStat }
    model ++> pages.index { OverviewView }
    svc.progress ++> ui.progress { progress, weekly_summary }
    svc.progress ++> pages.index { overview }
    ui.charts ++> ui.progress { StatTile, DayBars }
    ui.charts ++> pages.index { StatTile, DayBars }
    ui.common ++> ui.progress { Spinner, ErrorBox, EmptyState, error_text, mastery_level, percent }
    ui.tutor ++> pages.course { TutorTab }
    ui.shell ++> pages.index | pages.course { AppShell }
    ui.notes ++> pages.course { NotesTab }
}
