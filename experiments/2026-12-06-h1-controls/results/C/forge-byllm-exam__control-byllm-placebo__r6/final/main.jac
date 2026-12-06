import from store {
    analyze_feedback, add_feedback, delete_feedback, get_all_feedback,
    Feedback, Analysis
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
