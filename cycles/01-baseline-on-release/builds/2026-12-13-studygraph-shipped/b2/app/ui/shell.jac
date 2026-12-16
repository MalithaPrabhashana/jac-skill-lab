import asyncio;
import from "@jac/runtime" {
    Link,
    RemoteError,
    navigate,
    sign_out,
    useLocation,
    __getLocalStorage,
    __setLocalStorage,
}

def Shell(who: str, on_leave: Callable[[], None], children: any) -> JsxElement;

def ThemeButton -> JsxElement;

def use_theme(name: str);

def first_theme;
