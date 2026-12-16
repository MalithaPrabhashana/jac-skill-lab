"""The Progress tab: mastery per concept and course, the streak, questions answered over time and the weekly summary."""

import from "@jac/runtime" { Link, RemoteError }

def short_day(day: str) -> str;

def nice_top(n: int) -> int;

def ActivityChart(days: list[DayStat]) -> JsxElement;

def ProgressTab(course_id: str) -> JsxElement;

def local_day(offset: int) -> str;
