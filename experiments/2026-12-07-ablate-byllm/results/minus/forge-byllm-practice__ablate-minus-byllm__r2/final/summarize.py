import json
import os
from openai import OpenAI

client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

def summarize_text(text: str) -> dict:
    """Summarize text using OpenAI API. Returns dict with title, key_points, and sentiment."""
    try:
        response = client.chat.completions.create(
            model="gpt-4o-mini",
            messages=[
                {
                    "role": "system",
                    "content": "You are a helpful assistant that summarizes text concisely. Always respond with valid JSON.",
                }
                ,
                {
                    "role": "user",
                    "content": f"""Analyze this text and provide:
1. A short title (5-10 words max)
2. 3-5 key points as a bullet list
3. Overall sentiment (positive, negative, or neutral)

Respond ONLY with valid JSON in this exact format:
{{
    "title": "...",
    "key_points": ["point1", "point2", "point3"],
    "sentiment": "positive" or "negative" or "neutral"
}}

Text to summarize:
{text}""",
                }
            ],
            temperature=0.7,
        )

        result_text = response.choices[0].message.content
        result = json.loads(result_text)
        return result
    except Exception as e:
        return {
            "title": "Error summarizing",
            "key_points": [f"Failed to summarize: {str(e)}"],
            "sentiment": "neutral",
        }
