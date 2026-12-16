"""What every window's page shares: the key its calls carry, times as people read them, and news from the program."""

import from "@jac/runtime" { RemoteError }
import from js { JsNull }

def window_key -> str;

def window_intent -> str;

def when(changed: float) -> str;

def hear(does: Callable[[str, any], None]) -> any;

def unhear(listener: any);

def failure(e: Exception) -> str;

def untitled(title: str) -> str;

def first_line(text: str) -> str;

def size_text(size: int) -> str;

def later_focus(box: any);
