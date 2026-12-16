import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def AuthScreen(onDone: Callable[[], Coroutine[any, any, None]]) -> JsxElement;

def Logo -> JsxElement;

def Sketch -> JsxElement;
