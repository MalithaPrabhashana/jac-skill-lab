import from "@jac/runtime" { RemoteError, RemoteRejected, RemoteUnavailable, RemoteTimeout }

glob ICONS: dict[str, str] = {
    "plus": "M12 5v14M5 12h14",
    "menu": "M4 7h16M4 12h16M4 17h16",
    "close": "M6 6l12 12M18 6L6 18",
    "sun": "M12 4V2M12 22v-2M4 12H2M22 12h-2M6 6 4.6 4.6M19.4 19.4 18 18M6 18l-1.4 1.4M19.4 4.6 18 "
        "6M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8",
    "moon": "M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5Z",
    "exit": "M10 4H5v16h5M15 8l4 4-4 4M19 12H9",
    "upload": "M12 16V4M7 9l5-5 5 5M4 16v4h16v-4",
    "trash": "M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13",
    "edit": "M4 20h4L19 9l-4-4L4 16v4Z",
    "retry": "M4 11a8 8 0 1 1 2 6M4 11V5M4 11h6",
    "note": "M6 3h9l4 4v14H6ZM9 11h7M9 15h7",
    "image": "M4 5h16v14H4ZM4 16l5-5 4 4 3-3 4 4M15 9h.01",
    "spark": "M12 3l2 6 6 2-6 2-2 6-2-6-6-2 6-2Z",
    "send": "M4 12 20 4l-5 16-4-6-7-2Z",
    "fit": "M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5",
    "minus": "M5 12h14",
    "check": "M5 12l5 5 9-10",
};

def Icon(name: str) -> JsxElement;

def Spinner(label: str = "Loading") -> JsxElement;

def Problem(text: str, again: any = None, label: str = "Try again") -> JsxElement;

def Empty(title: str, text: str, children: any = None) -> JsxElement;

def Dialog(title: str, on_close: Callable[[], None], children: any) -> JsxElement;

def said(e: any) -> str;

def day_text(seconds: float) -> str;

def percent(part: float) -> str;

def courses_changed;

def tz -> int;
