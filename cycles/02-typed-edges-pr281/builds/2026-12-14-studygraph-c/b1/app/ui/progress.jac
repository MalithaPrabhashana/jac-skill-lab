"""The Progress tab: mastery per concept and per course, study streak, activity over time and an AI weekly summary."""

import from "@jac/runtime" { RemoteError }

glob BAND_ORDER: list[str] = ["strong", "learning", "weak", "new"];

def band_name(band: str) -> str;
def band_count(b: MasteryBands, band: str) -> int;
def BandBar(bands: MasteryBands, total: int) -> JsxElement;
def ActivityChart(days: list[DayActivity]) -> JsxElement;
def SummaryCard(
    course_id: str, summary: WeeklySummary | None, stale: bool, has_concepts: bool
) -> JsxElement;
def ProgressTab(course_id: str) -> JsxElement;
