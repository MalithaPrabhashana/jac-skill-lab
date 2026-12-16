impl ai_reason(e: Exception) -> str {
    text = str(e);
    low = text.lower();
    if "401" in low or "api key" in low or "403" in low {
        return "the AI service did not accept the app's API key";
    }
    if "429" in low or "rate limit" in low or "quota" in low {
        return "the AI service is busy or over its usage limit";
    }
    if "timed out" in low or "timeout" in low {
        return "the AI service took too long to answer";
    }
    if "connect" in low or "network" in low or "resolve" in low {
        return "the AI service could not be reached";
    }
    if "500" in low or "502" in low or "503" in low or "overloaded" in low {
        return "the AI service had a temporary problem";
    }
    first = text.split("\n")[0].strip();
    return first[:140] if first else "the AI service returned an error";
}
