"""The home page: the greeting the server gives."""

def:pub page -> JsxPage {
    has text: str = "...";

    async can with entry {
        text = await greet("jac");
    }

    return <h1>{text}</h1>;
}
