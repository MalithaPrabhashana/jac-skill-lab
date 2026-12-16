impl ai_problem(e: ByError) -> str {
    detail = str(e);
    print("AI call failed:", detail[:600]);
    low = detail.lower();
    if "401" in low or "api key" in low or "api_key" in low or "403" in low {
        return "the AI service did not accept the app's API key";
    }
    if "429" in low or "rate limit" in low or "quota" in low {
        return "the AI service is busy or out of quota";
    }
    if "timeout" in low or "timed out" in low {
        return "the AI took too long to answer";
    }
    if "connect" in low or "network" in low or "resolve" in low {
        return "the AI service could not be reached";
    }
    return "the AI service had a problem";
}
