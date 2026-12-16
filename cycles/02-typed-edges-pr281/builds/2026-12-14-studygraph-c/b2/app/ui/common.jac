"""Pieces every screen shares: spinners, error boxes with retry, empty states, mastery colours, dates and the theme."""

import from "@jac/runtime" { __getLocalStorage, __setLocalStorage }

def Spinner(label: str = "Loading") -> JsxElement;

def ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement;

def EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def ProgressBar(percent: int, failed: bool = False) -> JsxElement;

def mastery_level(m: float) -> str;

def mastery_color(m: float) -> str;

def pct(m: float) -> str;

def MasteryBadge(m: float) -> JsxElement;

def short_date(stamp: float) -> str;

def when_due(stamp: float) -> str;

def error_text(e: any) -> str;

def saved_theme -> str;

def apply_theme(theme: str);
