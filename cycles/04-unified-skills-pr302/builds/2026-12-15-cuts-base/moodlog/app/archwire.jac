graph layers {
    """What Moodlog keeps: each user's entries, and the shape an entry crosses in."""
    layer keeping { model | journal; }
    """What Moodlog shows: its pages, and the parts they are made of."""
    layer showing { web | pages.* | ui.* | loaders | moodchart | datepicker; }
}

graph spaces {
    space api: native { journal; }
    space site: browser { entry web; pages.* | ui.*; }

    app moodlog { run api; serve site; }
}

graph import {
    edge Shown: keeping --> showing;

    model ++> journal | ui.entry_form | pages.index | pages.new | pages.edit | pages.entry {
        EntryView,
    }
    journal ++> pages.index { list_entries, all_tags, delete_entry }
    journal ++> pages.edit | pages.entry { get_entry }
    journal ++> pages.entry { delete_entry }
    journal ++> ui.entry_form { add_entry, update_entry }

    ui.mood ++> ui.entry_form { MoodPicker }
    ui.mood ++> pages.index | pages.entry { MoodBadge }
    ui.tags ++> ui.entry_form { split_tags, TagChips }
    ui.tags ++> pages.index | pages.entry { TagChips }
    ui.markdown ++> pages.index | pages.entry | ui.entry_form { NoteView }
    loaders ++> ui.markdown { loadMarkdown, failureText }
    ui.dates ++> pages.index | pages.entry { nice_date }
    ui.dates ++> pages.new { today_iso }
    ui.dates ++> ui.mood_chart { days_ago_iso, short_date }
    model ++> ui.mood_chart { EntryView }
    loaders ++> ui.mood_chart { failureText }
    loaders --> moodchart { loadChart }
    moodchart ++> ui.mood_chart { drawMoodChart }
    ui.mood_chart ++> pages.index { MoodChart }
    loaders --> datepicker { loadDatePicker }
    datepicker ++> ui.date_field { attachDatePicker }
    loaders ++> ui.date_field { failureText }
    ui.date_field ++> ui.entry_form { DateField }
    journal ++> ui.entry_form { entry_dates }
    ui.entry_form ++> pages.new | pages.edit { EntryForm }
}
