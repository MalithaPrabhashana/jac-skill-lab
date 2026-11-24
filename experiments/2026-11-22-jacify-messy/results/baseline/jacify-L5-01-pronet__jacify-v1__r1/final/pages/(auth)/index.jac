import from "@jac/runtime" { useNavigate }

def:pub HomePage -> JsxPage {
    nav = useNavigate();

    can with entry {
        nav("/people");
    }

    <div></div>
}
