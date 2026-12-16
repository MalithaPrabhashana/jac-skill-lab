impl ai_failure(e: ByError, doing: str) -> str {
    detail = str(e);
    if "OPENAI_API_KEY" in detail or "401" in detail {
        return f"The AI could not {doing}: the server's OpenAI key is missing or was refused.";
    }
    if "timed out" in detail.lower() or "timeout" in detail.lower() {
        return f"The AI took too long to {doing}. Please try again.";
    }
    if "429" in detail {
        return f"The AI is busy right now and could not {doing}. Wait a moment and try again.";
    }
    return f"The AI could not {doing}. Please try again. ({detail[:160]})";
}

impl level_name(l: Level) -> str {
    if l == Level.EASY {
        return "easy";
    }
    if l == Level.HARD {
        return "hard";
    }
    return "medium";
}

impl kind_name(k: RelKind) -> str {
    if k == RelKind.PREREQUISITE_OF {
        return "prerequisite of";
    }
    if k == RelKind.PART_OF {
        return "part of";
    }
    return "related to";
}
