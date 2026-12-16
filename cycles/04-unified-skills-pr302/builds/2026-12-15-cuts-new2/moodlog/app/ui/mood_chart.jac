"""A chart.js line of mood by day over the last 30 days: a point's tooltip lists its tags, a click opens it."""

import from "@jac/runtime" { navigate }
import from js { JsNull }

glob MOOD_COLOURS: list[str] = ["#999999", "#d64545", "#e8873a", "#c9a227", "#6aa84f", "#2e9d6e"];

def:pub MoodChart(entries: list[EntryView], days: int = 30) -> JsxElement;
