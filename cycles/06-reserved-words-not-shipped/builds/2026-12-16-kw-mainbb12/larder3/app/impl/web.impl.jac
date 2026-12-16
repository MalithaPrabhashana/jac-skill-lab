impl app(children: any) -> JsxElement {
    can with entry {
        saved = localStorage.getItem("larder-theme");
        dark = saved == "dark"
            or (saved != "light" and window.matchMedia("(prefers-color-scheme: dark)").matches);
        document.documentElement.setAttribute("data-theme", "dark" if dark else "light");
    }
    return <>{children}</>;
}
