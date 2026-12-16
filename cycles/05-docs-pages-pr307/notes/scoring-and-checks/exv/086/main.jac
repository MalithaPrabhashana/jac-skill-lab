def Counter -> JsxElement {
    has count: int = 0;

    return <button onClick={lambda { count = count + 1; }}>{count}</button>;
}
