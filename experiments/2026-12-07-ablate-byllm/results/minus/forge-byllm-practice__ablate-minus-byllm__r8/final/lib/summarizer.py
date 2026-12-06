import os
import json
import httpx

def summarize_text(text: str) -> dict:
    """Summarize text using OpenAI API and return title, key points, and sentiment."""
    api_key = os.environ.get("OPENAI_API_KEY", "sandbox")
    base_url = os.environ.get("OPENAI_BASE_URL", "http://172.18.0.2:8080/v1")

    client = httpx.Client()

    prompt = f"""Analyze the following text and provide:
1. A short title (5-10 words max)
2. 3-5 key points (bullet points)
3. Overall sentiment: positive, negative, or neutral

Text: {text}

Respond ONLY with valid JSON in this exact format:
{{
  "title": "short title here",
  "key_points": ["point 1", "point 2", "point 3"],
  "sentiment": "positive"
}}"""

    response = client.post(
        f"{base_url}/chat/completions",
        headers={"Authorization": f"Bearer {api_key}"},
        json={
            "model": "gpt-4o-mini",
            "messages": [{"role": "user", "content": prompt}],
            "temperature": 0.7,
        },
    )

    response.raise_for_status()
    result = response.json()

    content = result["choices"][0]["message"]["content"]
    summary = json.loads(content)

    return summary
