import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }
import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

glob llm_model = Model(model_name="gpt-4o-mini");

node Question {
    has id: str;
    has question_text: str;
    has created_at: float;
    has answer_text: str = "";
}

edge Authored: Root --> Question {}

def:protect save_question(text: str) -> str {
    id: str = text[:30] + "_" + str(int(time.time() * 1000));
    q = Question(id=id, question_text=text, created_at=time.time());
    root +>:Authored:+> q;
    return id;
}

def:pub ask_stream(question_id: str, question_text: str) -> None {
    questions: list[Question] = [root -->][?:Question];
    q_node: Question | None = None;
    for q in questions {
        if q.id == question_id {
            q_node = q;
            break;
        }
    }

    def stream -> Generator[str, None, None] {
        full = generate_answer(question_text);
        for w in full.split(" ") {
            time.sleep(0.03);
            yield w + " ";
        }
    }
    report stream();
}

def:protect save_answer(question_id: str, answer_text: str) -> None {
    questions: list[Question] = [root -->][?:Question];
    for q in questions {
        if q.id == question_id {
            q.answer_text = answer_text;
            break;
        }
    }
}

def:protect get_questions() -> list[dict[str, any]] {
    questions: list[Question] = [root -->][?:Question];
    result: list[dict[str, any]] = [];
    for q in questions {
        result.append({
            "id": q.id,
            "question": q.question_text,
            "answer": q.answer_text,
            "created_at": q.created_at
        });
    }
    result.sort(key=lambda (x: dict[str, any]) { return -x["created_at"]; });
    return result;
}

def:priv generate_answer(question: str) -> str by llm_model();

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{minHeight: "100vh", backgroundColor: "#f9fafb"}}>
        {loggedIn and <nav style={{backgroundColor: "#fff", borderBottom: "1px solid #e5e7eb", padding: "1rem"}}>
            <div style={{maxWidth: "1200px", margin: "0 auto", display: "flex", justifyContent: "space-between", alignItems: "center"}}>
                <h1 style={{margin: "0", fontSize: "1.5rem", fontWeight: "600"}}>StudyStream</h1>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{padding: "0.5rem 1rem", backgroundColor: "#ef4444", color: "white", border: "none", borderRadius: "0.375rem", cursor: "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
