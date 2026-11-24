import from store { Question, QuestionSummary, QuestionView, ask_question, list_questions, get_question, save_answer }
import from ai { stream_answer }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
