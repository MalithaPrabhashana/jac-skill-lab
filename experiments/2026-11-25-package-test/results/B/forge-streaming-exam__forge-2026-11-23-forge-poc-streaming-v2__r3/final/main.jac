import from store { Question, add_question, list_questions, get_question, ask_streaming, save_answer }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
