import from "@jac/runtime" { RemoteError }

glob ICONS: dict[str, str] = {
    "plus": "M12 5v14M5 12h14",
    "x": "M18 6 6 18M6 6l12 12",
    "menu": "M4 6h16M4 12h16M4 18h16",
    "trash": "M3 6h18M8 6V4h8v2M19 6l-1 14H6L5 6M10 11v6M14 11v6",
    "upload": "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M17 8l-5-5-5 5M12 3v12",
    "pdf": "M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6M9 13h6M9 17h6",
    "image": "M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM8.5 10a1.5 "
        "1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3zM21 15l-5-5L5 21",
    "text": "M4 7V4h16v3M9 20h6M12 4v16",
    "notes": "M4 19.5A2.5 2.5 0 0 1 6.5 17H20V2H6.5A2.5 2.5 0 0 0 4 4.5v15zM20 17v5H6.5A2.5 2.5 0 "
        "0 1 4 19.5",
    "graph": "M18 8a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM6 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM18 22a3 3 0 1 0 "
        "0-6 3 3 0 0 0 0 6zM8.6 13.5l6.8 4M15.4 6.5l-6.8 4",
    "quiz": "M9 11l3 3L22 4M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11",
    "chat": "M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z",
    "chart": "M3 3v18h18M18 17V9M13 17V5M8 17v-3",
    "sun": "M12 17a5 5 0 1 0 0-10 5 5 0 0 0 0 10zM12 1v2M12 21v2M4.2 4.2l1.4 1.4M18.4 18.4l1.4 "
        "1.4M1 12h2M21 12h2M4.2 19.8l1.4-1.4M18.4 5.6l1.4-1.4",
    "moon": "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z",
    "logout": "M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9",
    "refresh": "M23 4v6h-6M1 20v-6h6M3.5 9a9 9 0 0 1 14.8-3.4L23 10M1 14l4.6 4.4A9 9 0 0 0 20.5 15",
    "alert": "M12 9v4M12 17h.01M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 "
        "0 0-3.4 0z",
    "check": "M20 6 9 17l-5-5",
    "sparkles": "M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9zM19 15l.9 2.1L22 "
        "18l-2.1.9L19 21l-.9-2.1L16 18l2.1-.9z",
    "edit": "M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z",
    "arrow": "M5 12h14M12 5l7 7-7 7",
    "eye": "M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z",
    "flame": "M8.5 14.5A2.5 2.5 0 0 0 11 12c0-1.4-.5-2-1-3-1.1-2.1-.2-4 2-6 .5 2.5 2 4.9 4 6.5 2 "
        "1.6 3 3.5 3 5.5a7 7 0 1 1-14 0c0-1.2.4-2.3 1-3.3.4 1.3 1.4 2.3 2.5 2.8z",
    "send": "M22 2 11 13M22 2l-7 20-4-9-9-4z",
    "paste": "M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2M9 2h6v4H9z",
    "target": "M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20zM12 18a6 6 0 1 0 0-12 6 6 0 0 0 0 12zM12 "
        "14a2 2 0 1 0 0-4 2 2 0 0 0 0 4z",
    "calendar": "M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM16 2v4M8 "
        "2v4M3 10h18",
    "link": "M10 13a5 5 0 0 0 7.5.5l3-3a5 5 0 0 0-7-7l-1.7 1.7M14 11a5 5 0 0 0-7.5-.5l-3 3a5 5 0 0 "
        "0 7 7l1.7-1.7",
    "fit": "M8 3H5a2 2 0 0 0-2 2v3M21 8V5a2 2 0 0 0-2-2h-3M3 16v3a2 2 0 0 0 2 2h3M16 21h3a2 2 0 0 "
        "0 2-2v-3",
};

def Icon(name: str, size: int = 18) -> JsxElement;

def band(mastery: float, reviews: int) -> str;

def band_color(b: str) -> str;

def band_label(b: str) -> str;

def pct(v: float) -> str;

def err_text(e: any) -> str;

def fmt_date(iso: str) -> str;

def fmt_day(iso: str) -> str;

def due_text(due: str) -> str;

def notify_courses;

def Spinner(label: str = "Loading...", big: bool = False) -> JsxElement;

def ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement | None;

def EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def MasteryBadge(mastery: float, reviews: int) -> JsxElement;

def Meter(value: float, color: str = "var(--accent)") -> JsxElement;

def Modal(title: str, onClose: any, children: any = None, wide: bool = False) -> JsxElement;
