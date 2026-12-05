import os
import json
import requests


def get_answer(query: str) -> str:
    """Call OpenAI API and return the answer."""
    api_key = os.getenv("OPENAI_API_KEY")
    api_base = os.getenv("OPENAI_API_BASE", "https://api.openai.com/v1")

    if not api_key:
        return "Error: OPENAI_API_KEY not set"

    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    }

    data = {
        "model": "gpt-4o-mini",
        "messages": [{"role": "user", "content": query}],
        "stream": True,
        "temperature": 0.7
    }

    answer = ""
    try:
        response = requests.post(
            f"{api_base}/chat/completions",
            json=data,
            headers=headers,
            stream=True,
            timeout=30
        )
        response.raise_for_status()

        for line in response.iter_lines():
            if not line:
                continue

            line_str = line.decode("utf-8") if isinstance(line, bytes) else line

            if line_str.startswith("data: "):
                json_str = line_str[6:]
                if json_str == "[DONE]":
                    break
                try:
                    chunk = json.loads(json_str)
                    if "choices" in chunk and len(chunk["choices"]) > 0:
                        delta = chunk["choices"][0].get("delta", {})
                        content = delta.get("content", "")
                        if content:
                            answer += content
                except:
                    pass
    except Exception as e:
        answer = f"Error: Could not get response from AI. {str(e)}"

    return answer
