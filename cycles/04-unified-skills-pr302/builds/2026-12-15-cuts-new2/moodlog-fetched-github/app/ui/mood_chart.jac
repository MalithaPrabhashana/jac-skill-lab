"""A line chart of mood by day for the last 30 days, drawn with chart.js: hovering a day shows its tags, clicking opens it."""

import from js { JsNull }
import from "@jac/runtime" { Link, navigate }

obj ChartDay {
    has day: str,
        label: str,
        mood: int,
        id: str,
        tags: list[str];
}

def last_days(days: list[DayMood], count: int) -> list[ChartDay];

def chart_config(window_days: list[ChartDay]) -> dict[str, any];

def draw_chart(lib: any, canvas: any, window_days: list[ChartDay]) -> any;

def MoodTable(window_days: list[ChartDay]) -> JsxElement;

def MoodChart(days: list[DayMood]) -> JsxElement;
