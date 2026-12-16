graph layers {
    layer shapes { shared.model; }
    layer rules { shared.review | shared.layout | shared.markup; }
    layer reading { server.passages; }
    layer asking { server.ai; }
    layer keeping { server.study; }
    layer notebook { server.notes; }
    layer desk { server.courses | server.concepts | server.quizzes | server.tutor; }
    layer board { server.progress; }
    layer basics { ui.parts | ui.session; }
    layer views {
        ui.auth | ui.sidebar | ui.shell | ui.notes | ui.map | ui.quiz | ui.tutor | ui.progress;
    }
    layer routes { pages.* | web; }
}

graph spaces {
    space api: native { server.*; }

    space site: browser { entry web; pages.* | ui.*; }

    app studygraph { run api; serve site; }
}

graph import {
    edge ShapesAsk: shapes --> asking;
    edge ShapesKeep: shapes --> keeping;
    edge ShapesNotes: shapes --> notebook;
    edge ShapesDesk: shapes --> desk;
    edge ShapesBoard: shapes --> board;
    edge RulesKeep: rules --> keeping;
    edge RulesDesk: rules --> desk;
    edge RulesBoard: rules --> board;
    edge ReadKeep: reading --> keeping;
    edge ReadNotes: reading --> notebook;
    edge ReadDesk: reading --> desk;
    edge AskNotes: asking --> notebook;
    edge AskDesk: asking --> desk;
    edge AskBoard: asking --> board;
    edge KeepNotes: keeping --> notebook;
    edge KeepDesk: keeping --> desk;
    edge KeepBoard: keeping --> board;
    edge NotesDesk: notebook --> desk;
    edge DeskBoard: desk --> board;
    edge ShapesBasics: shapes --> basics;
    edge ShapesViews: shapes --> views;
    edge ShapesRoutes: shapes --> routes;
    edge RulesBasics: rules --> basics;
    edge RulesViews: rules --> views;
    edge DeskViews: desk --> views;
    edge DeskRoutes: desk --> routes;
    edge NotesViews: notebook --> views;
    edge BoardViews: board --> views;
    edge BasicsViews: basics --> views;
    edge BasicsRoutes: basics --> routes;
    edge ViewsRoutes: views --> routes;

    shared.model ++> server.ai { Difficulty, LinkKind, QuestionKind }
    shared.model ++> server.study {
        Cite,
        ConceptCard,
        Difficulty,
        LinkCard,
        LinkKind,
        NoteStatus,
        QuestionKind,
        SourceCard,
        WeekCard,
    }
    shared.model ++> server.notes { NoteCard, NoteStatus, NoteText, Progress, Stage }
    shared.model ++> server.courses { CourseCard, Overview }
    shared.model ++> server.concepts {
        ConceptCard,
        CourseMap,
        LinkKind,
        Suggestion,
        SuggestionReply,
    }
    shared.model ++> server.quizzes {
        QuestionCard,
        QuestionKind,
        QuizCard,
        QuizDesk,
        QuizLine,
        QuizReply,
    }
    shared.model ++> server.tutor { Cite, Piece, PieceKind, TurnCard }
    shared.model ++> server.progress { DayBar, ProgressBoard, WeekCard, WeekReply }

    shared.review ++> server.study { Schedule, day_of, streak }
    shared.review ++> server.concepts { Band, band }
    shared.review ++> server.quizzes { Band, PASS, band, reviewed }
    shared.review ++> server.progress { DAY, day_of }

    server.passages ++> server.study { keys }
    server.passages ++> server.notes { keys, pieces }
    server.passages ++> server.quizzes { Passage, best, pieces }
    server.passages ++> server.tutor { Passage, best, pieces }

    server.ai ++> server.notes {
        Brief,
        NOTHING,
        UNREADABLE,
        excuse,
        find_concepts,
        relate,
        transcribe,
    }
    server.ai ++> server.concepts { Brief, excuse, missing_links }
    server.ai ++> server.quizzes { Draft, Grade, Topic, excuse, mark, write_questions }
    server.ai ++> server.tutor { Earlier, Extract, excuse, teach }
    server.ai ++> server.progress { Standing, excuse, look_back }

    server.study ++> server.notes {
        Course,
        HasConcept,
        HasNote,
        Mentions,
        Note,
        forget_note,
        link,
        merge,
        my_course,
        note_in,
    }
    server.study ++> server.courses {
        Course,
        HasConcept,
        HasNote,
        Takes,
        due_in,
        forget_course,
        mastery_of,
        my_course,
        my_streak,
    }
    server.study ++> server.concepts {
        Foundations,
        HasConcept,
        concept_card,
        concept_in,
        link,
        links_of,
        my_course,
        weakest_first,
    }
    server.study ++> server.quizzes {
        About,
        Asks,
        Concept,
        Course,
        HasConcept,
        HasQuiz,
        Mentions,
        Question,
        Quiz,
        concept_card,
        due_in,
        my_course,
        weakest_first,
    }
    server.study ++> server.tutor { HasNote, HasTurn, Turn, my_course }
    server.study ++> server.progress {
        About,
        Course,
        HasConcept,
        HasQuiz,
        HasWeek,
        Week,
        answers_in,
        concept_card,
        mastery_of,
        my_course,
        my_streak,
        weakest_first,
    }

    server.notes ++> server.courses { reading }
    server.quizzes ++> server.progress { quiz_score }

    shared.model ++> ui.session { Overview }
    shared.model ++> ui.sidebar { CourseCard }
    shared.model ++> ui.shell { Overview }
    shared.model ++> ui.notes { NoteCard, NoteStatus, NoteText, Progress, Stage }
    shared.model ++> ui.map {
        ConceptCard,
        CourseMap,
        Difficulty,
        LinkKind,
        Suggestion,
        SuggestionReply,
    }
    shared.model ++> ui.quiz { QuestionCard, QuestionKind, QuizCard, QuizDesk, QuizReply }
    shared.model ++> ui.tutor { Cite, Piece, PieceKind, TurnCard }
    shared.model ++> ui.progress { DayBar, ProgressBoard, WeekCard, WeekReply }
    shared.model ++> pages.course { CourseCard, NoteStatus }
    shared.review ++> ui.parts { Band, band }
    shared.layout ++> ui.map { Spot, arrange, two_lines }

    shared.markup ++> ui.tutor { spans }

    server.courses ++> ui.sidebar { add_course }
    server.courses ++> ui.shell { overview }
    server.courses ++> pages.course { delete_course, rename_course }
    server.notes ++> ui.notes { add_note, delete_note, list_notes, open_note, process_note }
    server.concepts ++> ui.map { add_link, course_map, suggest_links, weak_foundations }
    server.quizzes ++> ui.quiz { answer_question, end_quiz, quiz_desk, see_quiz, start_quiz }
    server.tutor ++> ui.tutor { answer_turn, ask, chat }
    server.progress ++> ui.progress { progress_board, write_week }

    ui.parts ++> ui.auth { Problem, said }
    ui.parts ++> ui.sidebar { Icon, Problem, Ring, said }
    ui.parts ++> ui.shell { Busy, Icon, Problem, said }
    ui.parts ++> ui.notes { Busy, Confirm, Icon, Problem, Sheet, date_of, percent, plural, said }
    ui.parts ++> ui.map {
        Busy,
        Empty,
        Icon,
        MasteryBar,
        Problem,
        Ring,
        band_class,
        band_name,
        percent,
        plural,
        said,
        when_due,
    }
    ui.parts ++> ui.quiz {
        Busy,
        Empty,
        Icon,
        Problem,
        Ring,
        band_class,
        date_of,
        percent,
        plural,
        said,
        when_due,
    }
    ui.parts ++> ui.tutor { Busy, Empty, Icon, Problem, said }
    ui.parts ++> ui.progress {
        Busy,
        Empty,
        JsNone,
        MasteryBar,
        Problem,
        band_class,
        date_of,
        percent,
        plural,
        said,
    }
    ui.parts ++> pages.index { Empty, MasteryBar, percent, plural }
    ui.parts ++> pages.course { Confirm, Empty, Icon, Problem, Sheet, percent, plural, said }
    ui.session ++> ui.sidebar { use_session }
    ui.session ++> ui.shell { Session, Shared, clock_offset }
    ui.session ++> ui.progress { clock_offset }
    ui.session ++> pages.index { use_session }
    ui.session ++> pages.course { use_session }
    ui.auth ++> ui.sidebar { Logo }
    ui.auth ++> ui.shell { AuthScreen, Logo }
    ui.sidebar ++> ui.shell { Sidebar }
    ui.sidebar ++> pages.index { NewCourse }
    ui.shell ++> pages.layout { Shell }
    ui.notes ++> pages.course { NoteSheet, NotesTab, use_desk }
    ui.map ++> pages.course { MapTab }
    ui.quiz ++> pages.course { QuizTab }
    ui.tutor ++> pages.course { TutorTab }
    ui.progress ++> pages.course { ProgressTab }
}
