impl Loading(text: str = "Loading…") -> JsxElement {
    return <div className="loading" role="status" aria-live="polite">
        <span className="spinner" aria-hidden="true"></span>
        <span>{text}</span>
    </div>;
}

impl ErrorBox(message: str, onRetry: any = None) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="notice error" role="alert">
        <span>{message}</span>
        {<button className="btn small" onClick={onRetry}>Try again</button>
            if onRetry is not None
            else None}
    </div>;
}

impl Done(message: str) -> JsxElement | None {
    if message == "" {
        return None;
    }
    return <div className="notice ok" role="status">{message}</div>;
}
