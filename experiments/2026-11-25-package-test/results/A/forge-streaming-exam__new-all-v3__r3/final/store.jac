node Question {
    has text: str = "",
        answer: str = "",
        is_streaming: bool = False,
        created_at: float = 0.0,
        updated_at: float = 0.0;
}

def:protect create_question(text: str) -> Question {
    import time;
    import subprocess;
    import os;
    import json;

    now: float = time.time();
    q: Question = root ++> Question(
        text=text.strip(),
        is_streaming=True,
        created_at=now,
        updated_at=now
    );
    q_id: str = jid(q);
    generate_answer_sync(q_id, text.strip());
    return q;
}

def generate_answer_sync(q_id: str, text: str) -> bool {
    import subprocess;
    import json;
    import os;

    api_key: str = os.environ.get("OPENAI_API_KEY", "");
    if not api_key {
        update_question_answer(q_id, "Error: OPENAI_API_KEY not set");
        return False;
    }

    cmd: list[str] = [
        "python3", "-c",
        "import os, json, sys; from openai import OpenAI; " +
        "client = OpenAI(api_key=os.environ.get('OPENAI_API_KEY')); " +
        "stream = client.chat.completions.create(model='gpt-4o-mini', " +
        "messages=[{'role': 'user', 'content': json.loads(sys.argv[1])}], stream=True); " +
        "answer = ''; " +
        "[sys.stdout.write(chunk.choices[0].delta.content or '') and sys.stdout.flush() " +
        "for chunk in stream if chunk.choices[0].delta.content]; " +
        "sys.exit(0)",
        json.dumps(text)
    ];

    result: str = "";
    result = subprocess.check_output(cmd, text=True, env=os.environ.copy());
    update_question_answer(q_id, result);
    return True;
}

def:protect update_question_answer(id: str, answer: str) -> bool {
    import time;
    q: Question | None = get_question(id);
    if q is not None {
        q.answer = answer;
        q.is_streaming = False;
        q.updated_at = time.time();
        return True;
    }
    return False;
}

def:protect list_my_questions() -> list[Question] {
    questions: list[Question] = [root -->][?:Question];
    return sorted(questions, key=lambda (q: Question) -> float { return -q.created_at; });
}

def:protect get_question(id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == id {
            return q;
        }
    }
    return None;
}

def:protect stop_streaming(id: str) -> bool {
    q: Question | None = get_question(id);
    if q is not None {
        q.is_streaming = False;
        return True;
    }
    return False;
}
