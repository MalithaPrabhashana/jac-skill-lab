import from store { Question }
import from ai { stream_answer_to_question }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
