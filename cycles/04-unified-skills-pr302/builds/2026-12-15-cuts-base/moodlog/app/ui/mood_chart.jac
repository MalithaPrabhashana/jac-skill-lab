"""The chart of mood by date over the last 30 days, and its table; a message when chart.js cannot load."""

import from "@jac/runtime" { navigate }

obj DayPoint {
    has date: str,
        label: str,
        mood: int | None,
        tags: list[str],
        id: str;
}

def last_30_days(entries: list[EntryView]) -> list[DayPoint];

def MoodChart(entries: list[EntryView]) -> JsxElement;
