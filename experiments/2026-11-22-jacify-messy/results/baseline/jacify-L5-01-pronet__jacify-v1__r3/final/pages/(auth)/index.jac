import from "@jac/runtime" { useNavigate }

def:pub HomeRedirect -> JsxPage {
    nav = useNavigate();

    can with entry { nav("/people"); }

    <div></div>
}
