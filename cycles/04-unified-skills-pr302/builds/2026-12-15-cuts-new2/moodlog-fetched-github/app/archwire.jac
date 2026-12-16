graph layers {
    journal | web | eco.web.kit.libs;

    """The pages, one for each address of the site, and the layout around them."""
    layer screens { pages.*; }

    """The parts pages are drawn with: moods, entry cards, the entry form, Markdown, chart, date picker."""
    layer parts { ui.*; }
}

graph spaces {
    space api: native { journal; }
    space browser_site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve browser_site; }
}

graph import {
    """The pages and their parts call the journal's endpoints, and take its types."""
    edge Journal: journal --> screens | parts;
    """The parts load the npm libraries on demand, through the loaders."""
    edge Libs: eco.web.kit.libs --> parts;
    """Pages are drawn with the parts; the parts never reach a page."""
    edge Parts: parts --> screens;

    journal ++> pages.index { list_entries, all_tags, entry_days, EntryView, DayMood }
    journal ++> pages.entry { get_entry, delete_entry, EntryView }
    journal ++> pages.edit { get_entry, EntryView }
    journal ++> ui.entry_form { add_entry, update_entry, all_tags, entry_days, EntryView, DayMood }
    journal ++> ui.entry_card { EntryView }

    ui.moods ++> ui.entry_card { MoodBadge, TagChip, pretty_day, mood_color }
    ui.moods ++> ui.entry_form { TagChip, mood_color, mood_face, mood_name, today_text }
    ui.moods ++> pages.index { TagChip }
    ui.moods ++> pages.entry { MoodBadge, pretty_day, mood_color }
    ui.entry_card ++> pages.index { EntryCard }
    ui.entry_form ++> pages.new | pages.edit { EntryForm }

    eco.web.kit.libs ++> ui.markdown { loadMarked }
    ui.loaded ++> ui.markdown { use_loaded, LibProblem }
    ui.markdown ++> ui.entry_form | ui.entry_card { Markdown }
    ui.markdown ++> pages.entry { Markdown }

    eco.web.kit.libs ++> ui.mood_chart { loadChart }
    journal ++> ui.mood_chart { DayMood }
    ui.loaded ++> ui.mood_chart { use_loaded, LibProblem }
    ui.moods ++> ui.mood_chart { mood_color, mood_face, mood_name, pretty_day, iso_of }
    ui.mood_chart ++> pages.index { MoodChart }

    eco.web.kit.libs ++> ui.date_field { loadFlatpickr }
    journal ++> ui.date_field { DayMood }
    ui.loaded ++> ui.date_field { use_loaded, LibProblem }
    ui.moods ++> ui.date_field { iso_of, mood_color, mood_name }
    ui.date_field ++> ui.entry_form { DateField }
}
