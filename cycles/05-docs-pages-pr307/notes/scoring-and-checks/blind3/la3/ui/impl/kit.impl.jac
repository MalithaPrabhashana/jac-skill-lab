impl money(amount: float) -> str {
    return f"${amount:.2f}";
}

impl Loading(text: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status">
        <span className="spinner" aria-hidden="true"></span>
        {text}
    </div>;
}

impl ErrorNote(
    text: str, on_retry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement {
    return <div className="notice error" role="alert">
        <span>{text}</span>
        {<button type="button" className="small" onClick={on_retry}>Try again</button>
            if on_retry is not None
            else None}
    </div>;
}

impl AllergenTags(allergens: list[str]) -> JsxElement {
    if len(allergens) == 0 {
        return <span className="tag plain">no listed allergens</span>;
    }
    return <span>{[<span key={a} className="tag">{a}</span> for a in allergens]}</span>;
}
