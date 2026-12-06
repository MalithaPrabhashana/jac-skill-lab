import from store {
    SummaryCard, SummaryView, add_summary, list_summaries, get_summary
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
