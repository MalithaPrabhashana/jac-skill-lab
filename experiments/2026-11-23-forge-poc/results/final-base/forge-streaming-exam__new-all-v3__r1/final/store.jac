import os;

node Question {
    has question: str,
        answer: str = "",
        created_at: int = 0;
}

def:protect add_question(question: str) -> Question {
    import time;
    q: Question = root ++> Question(
        question=question,
        created_at=int(time.time())
    );
    return q;
}

def:protect list_questions -> list[Question] {
    q_list: list[Question] = [root -->][?:Question];
    return sorted(q_list, key=lambda (q: Question) -> int { return -q.created_at; });
}

def:protect get_question(q_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == q_id {
            return q;
        }
    }
    return None;
}

def:protect update_answer(q_id: str, answer: str) {
    for q in [root -->][?:Question] {
        if jid(q) == q_id {
            q.answer = answer;
        }
    }
}

async def:protect ask_llm(question: str) -> str {
    import requests;

    api_key: str = os.getenv("OPENAI_API_KEY", "");
    base_url: str = os.getenv("OPENAI_API_BASE", "http://localhost:9000");

    if not api_key {
        return "Error: OPENAI_API_KEY not set in environment";
    }

    while base_url.endswith("/") {
        base_url = base_url[:-1];
    }

    headers: dict[str, str] = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    };

    payload: dict[str, any] = {
        "model": "gpt-4o-mini",
        "messages": [{"role": "user", "content": question}],
        "stream": False
    };

    try {
        response: any = requests.post(
            f"{base_url}/v1/chat/completions",
            json=payload,
            headers=headers,
            timeout=120
        );

        if response.status_code == 200 {
            data: dict[str, any] = response.json();
            if "choices" in data and len(data["choices"]) > 0 {
                return data["choices"][0]["message"]["content"];
            }
            return "Error: No response from API";
        }
        return f"Error: API returned status {response.status_code}";
    } except Exception as e {
        return f"Error calling API: {str(e)}";
    }
}
