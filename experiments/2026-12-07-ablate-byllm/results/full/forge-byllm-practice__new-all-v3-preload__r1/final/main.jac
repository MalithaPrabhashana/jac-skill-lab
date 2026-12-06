import from store { Sentiment, SummaryResult, Summary, summarize, add_summary, delete_summary, ListSummaries }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
