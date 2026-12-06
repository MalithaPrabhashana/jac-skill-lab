import from store { Feedback, add_feedback, remove_feedback, ListFeedback }
import from analysis { Sentiment }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
