import from store { Feedback, add_feedback, ListFeedback, Sentiment, analyze_feedback }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
