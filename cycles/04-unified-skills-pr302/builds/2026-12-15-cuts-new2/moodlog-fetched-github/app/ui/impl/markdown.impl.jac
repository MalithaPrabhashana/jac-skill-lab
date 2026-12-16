impl render_markdown(render: any, text: str) -> str | None {
    try {
        html: str = render(text);
        return html;
    } except Exception {
        return None;
    }
}

impl Markdown(text: str, className: str = "", quiet: bool = False) -> JsxElement {
    md = use_loaded(loadMarked);
    html = render_markdown(md.lib, text) if md.ready else None;

    if html is not None {
        return <div className={"markdown " + className}>{unsafe_html(html)}</div>;
    }
    if md.failed != "" and not quiet {
        return <div className={"markdown-failed " + className}>
            <LibProblem
                what="Markdown formatting"
                detail={md.failed}
                fallback="The note is shown as plain text."
            />
            <div className="note-plain">{text}</div>
        </div>;
    }
    return <div className={"note-plain " + className}>{text}</div>;
}
