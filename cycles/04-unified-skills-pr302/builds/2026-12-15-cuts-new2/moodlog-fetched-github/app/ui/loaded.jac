"""A library loaded on demand, as a hook that says whether it is ready or why it failed, and the message for a failure."""

obj Loaded {
    has ready: bool,
        failed: str,
        lib: any;
}

def use_loaded(load: Callable[[], any]) -> Loaded;

def LibProblem(what: str, detail: str, fallback: str = "") -> JsxElement;
