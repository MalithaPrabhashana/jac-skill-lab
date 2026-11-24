def:protect ask_question(question: str) -> str {
    # Will be implemented with proper Python support
    # For now return a placeholder
    return "Thank you for your question: " + question[:50] + "...\n\nThis is a demo of the Study Helper app. In production, your question would be sent to an LLM and the response would stream here in real-time.\n\nFeatures:\n- Login/signup for per-user data\n- Question history on the left\n- Real-time streaming responses\n- Stop button to pause the stream";
}

def:protect get_api_config -> dict[str, str] {
    return {"status": "configured"};
}
