impl access_key -> str {
    asked: any = new(URLSearchParams, window.location.search);
    given = asked.get("k");
    return "" if given is JsNull or given is None else str(given);
}

impl carries_files(e: any) -> bool {
    return e.dataTransfer is not None and bool(e.dataTransfer.types.includes("Files"));
}

impl refuse_files(e: any) {
    if carries_files(e) {
        e.preventDefault();
    }
}
