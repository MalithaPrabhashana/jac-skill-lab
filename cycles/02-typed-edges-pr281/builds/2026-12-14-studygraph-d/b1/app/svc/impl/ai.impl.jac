impl ai_reason(e: Exception) -> str {
    said = str(e).lower();
    if "401" in said or "403" in said or "api key" in said or "unauthorized" in said {
        return "the AI service rejected the app's API key";
    }
    if "429" in said or "rate limit" in said or "quota" in said {
        return "the AI service is busy or over its usage limit";
    }
    if "timeout" in said or "timed out" in said {
        return "the AI service took too long to answer";
    }
    if "connect" in said or "network" in said or "resolve" in said {
        return "the AI service couldn't be reached";
    }
    if "500" in said or "502" in said or "503" in said or "overloaded" in said {
        return "the AI service had a temporary problem";
    }
    return "the AI service returned an unexpected answer";
}
