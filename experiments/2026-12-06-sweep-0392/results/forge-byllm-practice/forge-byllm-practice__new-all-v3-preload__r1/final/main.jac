import from store { SummaryRecord, add_summary, list_summaries, remove_summary }

def:pub app(children: any) -> JsxElement {
    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        {children}
    </div>
}
