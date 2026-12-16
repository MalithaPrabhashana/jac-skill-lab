import from "@jac/runtime" { RemoteError, RemoteUnavailable }

glob PATHS: dict[str, str] = {
    "menu": "M4 7h16M4 12h16M4 17h16",
    "close": "M6 6l12 12M18 6 6 18",
    "plus": "M12 5v14M5 12h14",
    "minus": "M5 12h14",
    "sun": "M12 4V2M12 22v-2M4 12H2M22 12h-2M6.3 6.3 4.9 4.9M19.1 19.1l-1.4-1.4M17.7 "
        "6.3l1.4-1.4M4.9 19.1l1.4-1.4M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8",
    "moon": "M20 14.5A8.5 8.5 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5",
    "out": "M14 4h5v16h-5M10 8l-4 4 4 4M6 12h10",
    "trash": "M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v5M14 11v5",
    "pen": "M4 20h4L19 9l-4-4L4 16zM13 7l4 4",
    "upload": "M12 16V4M7 9l5-5 5 5M4 16v4h16v-4",
    "file": "M6 3h8l4 4v14H6zM14 3v4h4",
    "link": "M10 14a4 4 0 0 0 6 .4l3-3a4 4 0 0 0-5.7-5.7L12 7M14 10a4 4 0 0 0-6-.4l-3 3a4 4 0 0 0 "
        "5.700 5.700L12 17",
    "send": "M4 12 20 4l-5 16-4-6z",
    "check": "M5 12.500 10 17 19 7",
    "fit": "M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5",
    "spark": "M12 3l2 6.500 6.500 2.500-6.500 2.500L12 21l-2-6.500L3.500 12 10 9.500z",
};

def Icon(name: str) -> JsxElement;

def said(e: RemoteError) -> str;

def band_class(mastery: float) -> str;

def band_name(mastery: float) -> str;

def percent(share: float) -> str;

def plural(n: int, one: str) -> str;

def date_of(at: float) -> str;

def when_due(at: float) -> str;

def JsNone -> any;

def Ring(mastery: float, size: int = 18) -> JsxElement;

def MasteryBar(mastery: float, label: str) -> JsxElement;

def Busy(label: str) -> JsxElement;

def Problem(
    text: str, onRetry: Callable[[], any] | None = None, action: str = "Try again"
) -> JsxElement;

def Empty(title: str, text: str, children: any = None) -> JsxElement;

def Sheet(title: str, onClose: Callable[[], any], children: any, wide: bool = False) -> JsxElement;

def Confirm(
    title: str,
    text: str,
    action: str,
    onYes: Callable[[], Coroutine[any, any, None]],
    onClose: Callable[[], any],
) -> JsxElement;
