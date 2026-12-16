import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub SignIn(onDone: Callable[[], Coroutine[any, any, None]]) -> JsxElement;

def:pub Brand -> JsxElement;
