impl escape_html(text: str) -> str {
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(
        '"', "&quot;"
    );
}

impl safe_url(href: any) -> bool {
    url = str(href).strip().lower() if href else "";
    return not (
        url.startswith("javascript:") or url.startswith("vbscript:") or url.startswith("data:")
    );
}

impl keep_links_safe(token: any) {
    if (token.type == "link" or token.type == "image") and not safe_url(token.href) {
        token.href = "#";
    }
}

impl raw_html_as_text(token: any) -> str {
    return escape_html(str(token.text));
}

impl markdown_renderer -> any {
    if renderer is None {
        lib: any = await loadMarked();
        made: any = new(lib.Marked, {"gfm": True, "breaks": True});
        made.use({"walkTokens": keep_links_safe, "renderer": {"html": raw_html_as_text}});
        renderer = made;
    }
    return renderer;
}

impl Markdown(text: str) -> JsxElement {
    has html: str = "";
    has failed: str = "";

    async can with [text] entry {
        try {
            md: any = await markdown_renderer();
            html = str(md.parse(text));
            failed = "";
        } except Exception as err {
            failed = str(err);
        }
    }

    if failed != "" {
        return <div className="markdown">
            <p
                className="pkg-error small"
                role="alert"
            >Shown as plain text: the Markdown renderer (the marked package) failed to load. Reload the page to try again.</p>
            <div className="note plain">{text}</div>
        </div>;
    }
    return <div className="markdown">{unsafe_html(html)}</div>;
}
