impl explain(e: Exception) -> str {
    said = str(e);
    low = said.lower();
    if " 401" in said or "api key" in low or "api_key" in low {
        return "the AI service rejected its API key. Check OPENAI_API_KEY and try again.";
    }
    if " 429" in said or "rate limit" in low or "quota" in low {
        return "the AI service is busy or over its quota. Wait a moment and try again.";
    }
    if "timed out" in low or "timeout" in low {
        return "the AI took too long to answer. Please try again.";
    }
    if " 5" in said[:60] and "answered 5" in said {
        return "the AI service had a temporary problem. Please try again.";
    }
    if "doesn't fit" in low or "does not fit" in low {
        return "the AI's answer came back in an unexpected shape. Please try again.";
    }
    first = said.split("\n")[0];
    return first[:160] + ("..." if len(first) > 160 else "");
}
