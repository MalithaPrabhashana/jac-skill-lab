import from "@jac/runtime" { RemoteError, RemoteUnavailable }

glob ICONS: dict[str, str] = {
    "notes": "M6 3h9l4 4v14H6zM14 3v5h5M9 13h7M9 17h5",
    "map": "M6 17 11 7M13 7l5 9M8 18h8M12 8a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5M5.5 20.5a2.5 2.5 0 "
        "1 0 0-5 2.5 2.5 0 0 0 0 5M18.500 20.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5",
    "quiz": "M4 5h3v3H4zM4 14h3v3H4zM11 6.500h9M11 15.500h9",
    "tutor": "M4 5h16v11H11l-4 4v-4H4zM8 9h8M8 12h5",
    "progress": "M4 20V11M10 20V4M16 20v-6M21 20H3",
    "plus": "M12 5v14M5 12h14",
    "minus": "M5 12h14",
    "menu": "M4 7h16M4 12h16M4 17h16",
    "close": "M6 6l12 12M18 6 6 18",
    "trash": "M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13M10 11v5M14 11v5",
    "pencil": "M4 20l1-4L16 5l3 3L8 19zM14 7l3 3",
    "upload": "M12 16V4M7 9l5-5 5 5M4 16v4h16v-4",
    "sun": "M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8M12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.500 "
        "1.500M17.500 17.500 19 19M19 5l-1.500 1.500M6.500 17.500 5 19",
    "moon": "M20 14.500A8.500 8.500 0 0 1 9.500 4 8.500 8.500 0 1 0 20 14.500",
    "exit": "M14 4H5v16h9M10 12h11M17 8l4 4-4 4",
    "send": "M4 12 20 4l-5 16-3-7z",
    "retry": "M20 11a8 8 0 1 0-1 5M20 5v6h-6",
    "spark": "M12 3l2 6.500L20.500 12 14 14.500 12 21l-2-6.500L3.500 12 10 9.500z",
    "check": "M5 12.500 10 17.500 19 7",
    "image": "M4 5h16v14H4zM4 16l5-5 4 4 3-3 4 4M15.500 9.500h.01",
    "fit": "M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5",
    "flame": "M12 3c1 4 5 5.500 5 10.500a5 5 0 0 1-10 0c0-2 1-3 2-4 0 1.500.500 2.500 1.500 3C11 9 "
        "10.500 6 12 3",
};

def:pub Icon(name: str) -> JsxElement;

def:pub Busy(label: str) -> JsxElement;

def:pub Problem(
    message: str, onRetry: Callable[[], any] | None = None, label: str = "Try again"
) -> JsxElement;

def:pub Empty(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def:pub Dialog(
    title: str, onClose: Callable[[], any], children: any, wide: bool = False
) -> JsxElement;

def:pub Confirm(
    title: str,
    text: str,
    action: str,
    onConfirm: Callable[[], Coroutine[any, any, None]],
    onClose: Callable[[], any],
) -> JsxElement;

def told(e: RemoteError) -> str;

def percent(share: float) -> str;

def day(at: float) -> str;

def count(n: int, one: str, many: str) -> str;

def courses_changed;
