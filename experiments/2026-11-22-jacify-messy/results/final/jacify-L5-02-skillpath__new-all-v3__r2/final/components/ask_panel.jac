import from ai { ask }
import from components.text_field { TextField }

def:pub AskPanel -> JsxElement {
    has question: str = "",
        answer: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        answer = await ask(question);
    }

    <>
        <form onSubmit={submit}>
            <TextField value={question} placeholder="Question"
                onChange={lambda (v: str) { question = v; }}/>
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </>
}
