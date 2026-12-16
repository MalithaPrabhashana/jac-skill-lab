graph layers {
    layer shared { model; }
    layer core { server.store | server.ai; }
    layer service { server.api; }
    layer ui { ui.*; }
    layer pages { web | pages.*; }
}

graph spaces {
    space api: native { server.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    edge Shared: shared --> core | service | ui | pages;
    edge Core: core --> service;
    edge Calls: service --> ui | pages;
    edge Ui: ui --> pages;

    include model ++> server.store | server.ai | server.api;
    include server.store ++> server.api;
    include server.ai ++> server.api;

    include model ++> ui.notes | ui.conceptmap | ui.quiz | ui.tutor | ui.progress | pages.layout | pages.index | pages.course;
    ui.common ++> ui.auth { Icon, ErrorBox }
    ui.common ++> ui.notes { Icon, err_text, fmt_date, Spinner, ErrorBox, EmptyState, Meter, Modal }
    ui.common ++> ui.conceptmap {
        Icon,
        band,
        band_color,
        pct,
        due_text,
        err_text,
        Spinner,
        ErrorBox,
        EmptyState,
        MasteryBadge,
        Meter,
    }
    ui.common ++> ui.quiz {
        Icon,
        band,
        band_color,
        pct,
        due_text,
        err_text,
        fmt_date,
        Spinner,
        ErrorBox,
        EmptyState,
        MasteryBadge,
    }
    ui.common ++> ui.tutor { Icon, err_text, Spinner, ErrorBox, Modal }
    ui.common ++> ui.progress {
        Icon,
        band,
        band_color,
        pct,
        err_text,
        fmt_date,
        fmt_day,
        Spinner,
        ErrorBox,
        EmptyState,
        MasteryBadge,
        Meter,
    }
    ui.common ++> pages.layout { Icon, band, band_color, err_text, Spinner, ErrorBox }
    ui.common ++> pages.index {
        Icon,
        band,
        band_color,
        pct,
        err_text,
        notify_courses,
        Spinner,
        ErrorBox,
        Meter,
    }
    ui.common ++> pages.course {
        Icon,
        pct,
        err_text,
        notify_courses,
        Spinner,
        ErrorBox,
        EmptyState,
        Modal,
    }

    ui.auth ++> pages.layout { AuthScreen }
    ui.notes ++> pages.course { NotesTab }
    ui.conceptmap ++> pages.course { MapTab }
    ui.quiz ++> pages.course { QuizTab }
    ui.tutor ++> pages.course { TutorTab }
    ui.progress ++> pages.course { ProgressTab }

    server.api ++> pages.layout { list_courses, create_course }
    server.api ++> pages.index { list_courses, create_course }
    server.api ++> pages.course { list_courses, rename_course, delete_course }
    server.api ++> ui.conceptmap { get_graph, get_concept, suggest_missing_links, accept_link }
    server.api ++> ui.quiz {
        get_active_quiz,
        start_quiz,
        answer_question,
        finish_quiz,
        get_quiz_results,
        list_quizzes,
        list_courses,
    }
    server.api ++> ui.tutor { get_chat, ask_tutor, clear_chat, get_graph }
    server.api ++> ui.progress { get_progress, generate_summary }
    server.api ++> ui.notes {
        list_notes,
        add_note,
        add_text_note,
        get_note,
        delete_note,
        process_note,
    }
}
