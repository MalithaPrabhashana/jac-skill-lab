impl trouble(e: ByError) -> str {
    print("ai:", e);
    if "isn't set" in str(e) or "401" in str(e) {
        return "The AI is not set up on this server: its API key is missing or was refused.";
    }
    if "model_not_found" in str(e) {
        return "The AI model this server is set to use is not available any more. Whoever runs "
            "StudyGraph needs to choose another.";
    }
    return "The AI did not answer properly this time. Try again in a moment.";
}
