impl ai_problem(e: Exception) -> str {
    said = str(e);
    print(f"[studygraph] AI call failed: {type(e).__name__}: {said[0:300]}", flush=True);
    low = said.lower();
    if "401" in said or "api key" in low or "invalid_api_key" in low or "403" in said {
        return "the AI service turned down the app's API key";
    }
    if "429" in said or "rate limit" in low or "quota" in low {
        return "the AI service is busy or out of quota right now";
    }
    if "timeout" in low or "timed out" in low {
        return "the AI service took too long to answer";
    }
    if "connect" in low or "network" in low or "resolve" in low {
        return "the AI service could not be reached";
    }
    return "the AI service had a problem";
}
