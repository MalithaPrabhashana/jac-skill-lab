"""The Progress tab: mastery per concept and course, the study streak, charts over time and an AI weekly summary."""

import from "@jac/runtime" { Link, RemoteError }

glob MONTHS: list[str] = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
];

def short_day(day: str) -> str;

def most_answered(days: list[DayStat]) -> int;

def day_text(d: DayStat) -> str;

def band_count(c: CourseProgress, band: str) -> int;

def keep_concept(k: ConceptView, band: str) -> bool;

def Stat(value: str, label: str, hint: str = "") -> JsxElement;

def ActivityChart(days: list[DayStat]) -> JsxElement;

def ScoreChart(scores: list[ScorePoint]) -> JsxElement;

def CourseRow(c: CourseProgress, current: str) -> JsxElement;

def SummaryCard(
    summary: WeeklySummary | None, busy: bool, problem: str, stale: bool, canMake: bool, onMake: any
) -> JsxElement;

def ProgressTab(courseId: str) -> JsxElement;
