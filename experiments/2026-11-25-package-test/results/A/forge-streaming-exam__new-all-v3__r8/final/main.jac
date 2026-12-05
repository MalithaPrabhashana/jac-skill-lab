import from store { Question, add_question, save_answer, ListQuestions, get_question }
import from api { get_api_config }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
