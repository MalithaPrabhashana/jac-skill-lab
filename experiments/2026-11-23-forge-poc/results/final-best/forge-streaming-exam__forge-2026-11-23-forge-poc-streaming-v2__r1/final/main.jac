import time;
import uuid;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob reply_llm = Model(model_name="gpt-4o-mini");

node StudySession {
    has id: str;
    has question: str;
    has answer: str = "";
    has created_at: str = "";
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}

def:priv generate_reply(question: str) -> str by reply_llm();

def:protect add_session(question: str) -> StudySession {
    import datetime;
    created_at = str(datetime.datetime.now().isoformat());
    session_id = str(uuid.uuid4());
    return root ++> StudySession(id=session_id, question=question, answer="", created_at=created_at);
}

walker:protect GetSession {
    has target_id: str;
    has result: StudySession | None = None;
    can start with Root entry {
        visit [-->][?:StudySession];
    }
    can each with StudySession entry {
        if here.id == target_id {
            result = here;
        }
    }
}

def:protect get_session(session_id: str) -> StudySession | None {
    w = GetSession(target_id=session_id);
    root spawn w;
    return w.result;
}

walker:protect ListSessions {
    has reports: list[StudySession] = [];
    can start with Root entry {
        visit [-->][?:StudySession];
    }
    can each with StudySession entry {
        report here;
    }
}

def:protect ask(session_id: str, question: str) -> None {
    s = get_session(session_id);
    if s is None { return; }

    def stream -> Generator[str, None, None] {
        full = generate_reply(question);
        for w in full.split(" ") {
            time.sleep(0.05);
            yield w + " ";
        }
    }
    report stream();
}

def:protect save_answer(session_id: str, answer: str) -> None {
    s = get_session(session_id);
    if s is not None {
        s.answer = answer;
    }
}
