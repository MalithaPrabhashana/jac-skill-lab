impl friendly_error(e: ByError) -> str {
    detail = str(e).strip();
    low = detail.lower();
    if "401" in low or "api key" in low or "unauthorized" in low {
        return "The AI service turned down the app's API key, so this step couldn't run. Check the "
            "server's OPENAI_API_KEY, then try again.";
    }
    if "429" in low or "rate limit" in low or "quota" in low {
        return "The AI service is busy or over its usage limit right now. Wait a moment and try "
            "again.";
    }
    if "timed out" in low or "timeout" in low {
        return "The AI service took too long to answer. Please try again.";
    }
    if "500" in low or "502" in low or "503" in low or "504" in low or "overloaded" in low {
        return "The AI service is having trouble right now. Please try again in a minute.";
    }
    if "connect" in low or "network" in low or "dns" in low or "resolve" in low {
        return "The server couldn't reach the AI service. Check the connection and try again.";
    }
    if len(detail) > 160 {
        detail = detail[:160] + "...";
    }
    return "The AI couldn't finish this step (" + detail + "). Please try again.";
}
