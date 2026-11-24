import time;
import os;
import requests;
import from typing { Generator }

node Question {
    has text: str;
    has answer: str = "";
    has created_at: int = 0;
}

def get_llm_response(question: str) -> str {
    api_key = os.getenv("OPENAI_API_KEY", "");
    api_base = os.getenv("OPENAI_API_BASE", "https://api.openai.com/v1");

    if not api_key {
        return "Error: OPENAI_API_KEY environment variable not set";
    }

    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    };

    data = {
        "model": "gpt-4o-mini",
        "messages": [{"role": "user", "content": question}],
        "temperature": 0.7,
        "max_tokens": 2000
    };

    try {
        response = requests.post(f"{api_base}/chat/completions", json=data, headers=headers, timeout=30);
        result = response.json();
        if "choices" in result and len(result["choices"]) > 0 {
            return result["choices"][0]["message"]["content"];
        }
        return "Error: Unexpected API response format";
    } except Exception as e {
        return f"Error: {str(e)}";
    }
}

def:protect create_question(text: str) -> str {
    if not text.strip() {
        return "";
    }
    q = root ++> Question(text=text.strip(), created_at=int(time.time()));
    return jid(q);
}

def:protect stream_answer(question_id: str) -> None {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            full = get_llm_response(q.text);

            def stream -> Generator[str, None, None] {
                for w in full.split(" ") {
                    time.sleep(0.05);
                    yield w + " ";
                }
            }
            report stream();
            return;
        }
    }
}

def:protect save_answer(question_id: str, answer: str) -> bool {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            q.answer = answer;
            return True;
        }
    }
    return False;
}

def:protect list_questions -> list[Question] {
    return [root -->][?:Question];
}

def:protect delete_question(question_id: str) -> bool {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            del q;
            return True;
        }
    }
    return False;
}
