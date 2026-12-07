import from store { Message, add_message, list_messages, get_message, handoff_message, Sentiment, MessageAnalysis }
import from analyzer { analyze_message }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
