impl app(children: any) -> JsxElement {
    can with entry {
        apply_theme(saved_theme());
    }

    return <div className="app">{children}</div>;
}
