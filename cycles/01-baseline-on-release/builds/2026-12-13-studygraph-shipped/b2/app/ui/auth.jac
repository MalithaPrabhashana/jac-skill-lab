import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def AuthScreen(on_done: Callable[[], Coroutine[any, any, None]]) -> JsxElement;

def Mark -> JsxElement;
