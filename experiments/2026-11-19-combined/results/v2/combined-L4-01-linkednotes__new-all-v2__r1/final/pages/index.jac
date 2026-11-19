import from "@jac/runtime" { useNavigate }

def:pub Home -> JsxPage {
    nav = useNavigate();

    can with entry { nav("/notes"); }

    <div></div>
}
