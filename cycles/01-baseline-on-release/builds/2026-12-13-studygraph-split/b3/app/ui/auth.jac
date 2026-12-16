import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def AuthScreen(done: Callable[[], Coroutine[any, any, None]]) -> JsxElement;
