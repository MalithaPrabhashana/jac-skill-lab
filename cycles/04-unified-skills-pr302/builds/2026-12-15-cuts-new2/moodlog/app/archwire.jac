graph layers {
    """The pages, one for each address, and the layout around them."""
    layer pages { pages.*; }

    """The parts the pages are made of: forms, cards and small helpers."""
    layer ui { ui.*; }

    web | journal | model | lib.loaders;
}

graph spaces {
    space api: native { journal; }
    space site: browser { entry web; pages.* | ui.*; }

    app moodlog { run api; serve site; }
}

graph import {
    edge Model: model --> pages | ui;
    edge Journal: journal --> pages | ui;
    edge Ui: ui --> pages;
    edge Loaders: lib.loaders --> ui;

    model ++> journal { EntryView, clean_tags, day_problem, mood_problem }
    model ++> ui.entry_card { EntryView, mood_label }
    model ++> ui.entry_form { EntryView, day_problem, mood_problem, split_tags, mood_label }
    model ++> pages.index | pages.edit | pages.entry | pages.new { EntryView }
    model ++> pages.chart | ui.mood_chart { EntryView, mood_label }

    journal ++> pages.index { list_entries, all_tags, delete_entry }
    journal ++> pages.edit { get_entry }
    journal ++> pages.chart { list_entries }
    journal ++> pages.entry { get_entry, delete_entry }
    journal ++> ui.entry_form { save_entry, entry_days }

    ui.util ++> ui.entry_card { mood_face }
    ui.util ++> ui.entry_form { today_iso, mood_face, problem_text }
    ui.util ++> ui.auth_form | pages.edit | pages.entry { problem_text }
    ui.util ++> pages.index { problem_text, query_tag, show_tag_in_address }
    ui.util ++> pages.chart { problem_text, days_back }
    ui.util ++> ui.mood_chart { days_back }

    lib.loaders ++> ui.markdown { loadMarked }
    lib.loaders ++> ui.mood_chart { loadChart }
    lib.loaders ++> ui.date_picker { loadFlatpickr }
    ui.date_picker ++> ui.entry_form { DatePicker }
    ui.mood_chart ++> pages.chart { MoodChart }
    ui.markdown ++> ui.entry_card | ui.entry_form { Markdown }

    ui.auth_form ++> pages.layout { AuthForm }
    ui.entry_card ++> pages.index | pages.entry { EntryCard }
    ui.entry_form ++> pages.new | pages.edit { EntryForm }
}
