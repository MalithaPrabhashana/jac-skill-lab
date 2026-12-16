impl use_loaded(load: Callable[[], any]) -> Loaded {
    has lib: Ref[any] = Ref(None);
    has ready: bool = False;
    has failed: str = "";

    async can with entry {
        try {
            lib.current = await load();
            failed = "";
            ready = True;
        } except Exception as e {
            ready = False;
            failed = str(e).removeprefix("Error: ");
        }
    }

    return Loaded(ready=ready, failed=failed, lib=lib.current);
}

impl LibProblem(what: str, detail: str, fallback: str = "") -> JsxElement {
    return <div className="lib-problem" role="alert">
        <strong>{what} is not available right now.</strong>
        <span> {detail[0].upper() + detail[1:] if detail != "" else ""}.</span>
        {<span> {fallback}</span> if fallback != "" else None}
        <span> Check your connection and reload the page to try again.</span>
        <button
            type="button"
            className="small"
            onClick={lambda { window.location.reload(); }}
        >Reload</button>
    </div>;
}
