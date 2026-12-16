"""Focusdesk's window: the tasks, the timer and its alerts, the history and the settings."""

import "./focusdesk.css";
import asyncio;
import math;
import from "@jac/runtime" { RemoteError }

def clock(secs: float) -> str;

def span(secs: int) -> str;

def cell(secs: int) -> str;

def bar_width(total: int, top: int) -> int;

def time_left(t: Timer, at: float) -> float;

def:pub page -> JsxPage;
