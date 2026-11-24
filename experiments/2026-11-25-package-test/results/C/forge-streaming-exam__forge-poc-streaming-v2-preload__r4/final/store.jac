import os;
import time;
import json;
import requests;
import from typing { Generator }

node Question {
    has text: str,
        answer: str = "",
        created_at: int = 0;
}

def:protect add_question(text: str) -> Question {
    q = Question(text=text, created_at=int(time.time()));
    return root ++> q;
}

def:protect list_questions() -> list[Question] {
    return sorted([root -->][?:Question], key=lambda (q: Question) -> int { return -q.created_at; });
}

def:protect get_question(id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == id {
            return q;
        }
    }
    return None;
}

def:protect save_answer(question_id: str, answer_text: str) -> bool {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            q.answer = answer_text;
            return True;
        }
    }
    return False;
}

def:protect stream_answer(question_id: str) -> None {
    q = get_question(question_id);
    if q is None { return; }

    def stream -> Generator[str, None, None] {
        api_key = os.environ.get("OPENAI_API_KEY", "");
        api_base = os.environ.get("OPENAI_API_BASE") or os.environ.get("OPENAI_BASE_URL") or "https://api.openai.com/v1";

        url = f"{api_base}/chat/completions";
        headers = {
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json"
        };

        payload = {
            "model": "gpt-4o-mini",
            "messages": [{"role": "user", "content": q.text}],
            "stream": True
        };

        resp = requests.post(url, json=payload, headers=headers, stream=True);

        for line in resp.iter_lines() {
            if line {
                line_str = line.decode("utf-8") if isinstance(line, bytes) else line;
                if "data: " in line_str {
                    data_str = line_str[6:];
                    if data_str != "[DONE]" {
                        data = json.loads(data_str);
                        if "choices" in data and len(data["choices"]) > 0 {
                            choice = data["choices"][0];
                            if "delta" in choice and "content" in choice["delta"] {
                                chunk = choice["delta"]["content"];
                                yield chunk;
                            }
                        }
                    }
                }
            }
        }
    }

    report stream();
}
