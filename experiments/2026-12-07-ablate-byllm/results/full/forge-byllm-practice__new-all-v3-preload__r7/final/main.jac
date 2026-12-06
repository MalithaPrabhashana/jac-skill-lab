import from store { Summary, SummaryResult, Sentiment, summarize_text, add_summary, delete_summary, ListSummaries }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
