impl explain_ai_error(e: Exception) -> str {
    said = str(e);
    print("ai:", said, file=sys.stderr);
    low = said.lower();
    if "isn't set" in low or "api key" in low or "401" in low {
        return "The AI service refused this server's key. Ask whoever runs StudyGraph to check it.";
    }
    if "429" in low or "quota" in low {
        return "The AI service is busy right now. Wait a moment and try again.";
    }
    if "timed out" in low or "timeout" in low {
        return "The AI took too long to answer. Try again.";
    }
    return "The AI couldn't finish this. Nothing was lost, so you can try again.";
}
