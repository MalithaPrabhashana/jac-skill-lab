impl Spinner(label: str = "Loading…") -> JsxElement {
    return <div className="spinner" role="status" aria-live="polite">
        <span className="spinner-dot" aria-hidden="true"></span>
        <span>{label}</span>
    </div>;
}

impl ErrorBox(message: str, retry: any = None, retryLabel: str = "Try again") -> JsxElement {
    return <div className="error-box" role="alert">
        <span className="error-icon" aria-hidden="true">!</span>
        <p>{message}</p>
        {<button type="button" className="btn btn-small" onClick={retry}>{retryLabel}</button>
            if retry is not None
            else None}
    </div>;
}
