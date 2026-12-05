import os;
import json;
import time;
import requests;
import from typing { Generator }

node Question {
    has question: str,
        answer: str = "",
        created: float = 0.0,
        completed: bool = False;
}

def:protect ask(question: str) -> str {
    if not question.strip() { return ""; }

    api_key = os.environ.get("OPENAI_API_KEY", "");
    base_url = os.environ.get("OPENAI_BASE_URL", "http://localhost:8000/v1");

    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    };

    payload = {
        "model": "gpt-4o-mini",
        "messages": [
            {"role": "user", "content": question}
        ],
        "temperature": 0.7,
        "max_tokens": 2000
    };

    try {
        resp = requests.post(
            f"{base_url}/chat/completions",
            json=payload,
            headers=headers,
            timeout=30
        );

        if resp.status_code == 200 {
            data = resp.json();
            if "choices" in data and len(data["choices"]) > 0 {
                return data["choices"][0]["message"]["content"];
            }
        }
    } except Exception as e {
        return f"Error: {str(e)}";
    }

    return "";
}

def:protect stream_answer(question: str) {
    q = root ++> Question(
        question=question.strip(),
        created=time.time()
    );

    answer_text = ask(question);
    q.answer = answer_text;
    q.completed = True;

    def stream -> Generator[str, None, None] {
        for w in answer_text.split(" ") {
            time.sleep(0.03);
            yield w + " ";
        }
    }

    report stream();
}

def:protect list_questions -> list[Question] {
    return [root -->][?:Question];
}

def:protect get_question(qid: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == qid {
            return q;
        }
    }
    return None;
}

def:protect delete_question(qid: str) -> bool {
    for q in [root -->][?:Question] {
        if jid(q) == qid {
            del q;
            return True;
        }
    }
    return False;
}
