import os;
import json;
import datetime;
import subprocess;

node Root {}

node Question {
    has text: str;
    has created_at: str;
    has answer: str = "";
    has q_id: str = "";
}

def:protect save_question(text: str) -> dict[str, any] {
    created_at = str(datetime.datetime.now().isoformat());
    import uuid;
    q_id = str(uuid.uuid4());
    q = Question(text=text, created_at=created_at, q_id=q_id);
    root ++> q;
    return {
        "id": q_id,
        "text": text,
        "created_at": created_at,
        "answer": ""
    };
}

walker ListQuestions {
    has questions: list[dict[str, any]] = [];

    can start with Root entry {
        visit [-->][?:Question];
    }

    can each with Question entry {
        self.questions.append({
            "id": here.q_id,
            "text": here.text,
            "created_at": here.created_at,
            "answer": here.answer
        });
    }
}

def:protect list_questions() -> list[dict[str, any]] {
    w = ListQuestions();
    root spawn w;
    return w.questions;
}

walker GetQuestion {
    has target_id: str;
    has result: dict[str, any] | None = None;

    can start with Root entry {
        visit [-->][?:Question];
    }

    can each with Question entry {
        if here.q_id == self.target_id {
            result = {
                "id": here.q_id,
                "text": here.text,
                "created_at": here.created_at,
                "answer": here.answer
            };
        }
    }
}

def:protect get_question(qid: str) -> dict[str, any] | None {
    w = GetQuestion(target_id=qid);
    root spawn w;
    return w.result;
}

def:protect ask_question(question_id: str, question_text: str) -> dict[str, any] {
    api_key = os.getenv("OPENAI_API_KEY", "sandbox");
    api_base = os.getenv("OPENAI_API_BASE", "http://jsl-llm:8080/v1");
    model = "gpt-4o-mini";

    try {
        payload = {
            "model": model,
            "messages": [{"role": "user", "content": question_text}],
            "temperature": 0.7
        };

        result = subprocess.run(
            ["curl", "-s",
             "-H", "Authorization: Bearer " + api_key,
             "-H", "Content-Type: application/json",
             "-d", json.dumps(payload),
             api_base + "/chat/completions"],
            capture_output=True,
            text=True,
            timeout=120
        );

        if result.returncode == 0 {
            response = json.loads(result.stdout);
            if "choices" in response and len(response["choices"]) > 0 {
                answer_text = response["choices"][0].get("message", {}).get("content", "");
                return {
                    "success": True,
                    "answer": answer_text
                };
            } else {
                return {
                    "success": False,
                    "answer": "No response from API"
                };
            }
        }

        return {
            "success": False,
            "answer": f"API error: {result.stderr}"
        };
    } except error {
        return {
            "success": False,
            "answer": f"Error: {str(error)}"
        };
    }
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
