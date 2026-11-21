import from jaclang.client.client_runtime { navigate }

def:pub page -> JsxPage {
    can with entry {
        navigate("/notes");
    }

    <div></div>
}
