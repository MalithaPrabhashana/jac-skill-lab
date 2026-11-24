import from "@jac/runtime" { useNavigate }

def:pub HomePage -> JsxPage {
    nav = useNavigate();

    can with entry {
        nav("/decks");
    }

    <div></div>
}
