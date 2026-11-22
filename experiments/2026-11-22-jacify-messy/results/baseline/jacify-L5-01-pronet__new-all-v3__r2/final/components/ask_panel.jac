import from ai { ask }

def:pub AskPanel -> JsxElement {
    has question: str = "",
        answer: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        answer = await ask(question);
    }

    <>
        <form onSubmit={submit}>
            <input placeholder="Question" value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </>
}
