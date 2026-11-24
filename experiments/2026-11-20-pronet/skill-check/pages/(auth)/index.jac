import from ai { demo }

def:pub Home -> JsxPage {
    has answer: str = "";

    async def run {
        answer = await demo("printer broke");
    }

    <div>
        <h1>Home page</h1>
        <button onClick={lambda { run(); }}>Triage</button>
        <p>{answer}</p>
    </div>
}
