import from store { Summary, add_summary, list_summaries, remove_summary }

def:pub app(children: any) -> JsxElement {
    <div>
        {children}
    </div>
}
