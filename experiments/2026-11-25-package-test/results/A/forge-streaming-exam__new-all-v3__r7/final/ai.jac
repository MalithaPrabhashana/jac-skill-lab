import from store { set_streaming, update_answer }

def:protect stream_answer_to_question(question_id: str, question_text: str) -> None {
    os = __import__("os");
    json = __import__("json");
    urllib_request = __import__("urllib.request");

    api_key = os.getenv("OPENAI_API_KEY", "");
    if not api_key {
        update_answer(question_id, "Error: No API key configured");
        return;
    }

    set_streaming(question_id, True);

    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    };

    payload = {
        "model": "gpt-4o-mini",
        "messages": [{"role": "user", "content": question_text}],
        "stream": True,
        "temperature": 0.7
    };

    answer_text = "";
    error_msg = "";

    try {
        payload_json = json.dumps(payload);
        req = urllib_request.Request(
            "https://api.openai.com/v1/chat/completions",
            data=payload_json.encode("utf-8"),
            headers=headers
        );
        req.get_method = lambda { "POST"; };

        response = urllib_request.urlopen(req, timeout=120);

        for line_bytes in response {
            line = line_bytes.decode("utf-8").strip();
            if line.startswith("data: ") {
                data_str = line[6:];
                if data_str == "[DONE]" {
                    break;
                }
                if data_str {
                    data = json.loads(data_str);
                    if "choices" in data {
                        choices = data["choices"];
                        if len(choices) > 0 {
                            choice = choices[0];
                            if "delta" in choice {
                                delta = choice["delta"];
                                if "content" in delta {
                                    content = delta["content"];
                                    answer_text += content;
                                }
                            }
                        }
                    }
                }
            }
        }
        response.close();
    } except Exception as e {
        error_msg = f"Error: {str(e)}";
        answer_text = "Error: Could not get answer";
    }

    update_answer(question_id, answer_text);
}
