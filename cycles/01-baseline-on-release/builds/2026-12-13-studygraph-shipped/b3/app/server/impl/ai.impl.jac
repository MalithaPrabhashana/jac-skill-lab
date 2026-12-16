impl excuse(e: ByError) -> str {
    said = str(e);
    print("ai:", said, file=sys.stderr);
    low = said.lower();
    if said == UNREADABLE {
        return "No readable notes were found in this file. If it's a photo, try a sharper, "
            "well-lit one.";
    }
    if "401" in low or "api key" in low or "isn't set" in low {
        return "The AI isn't set up on this server: its OpenAI key is missing or refused.";
    }
    if "429" in low {
        return "The AI is busy or out of credit right now. Wait a moment, then try again.";
    }
    if "does not read" in low {
        return "The AI can't read this file. Try a PDF, PNG, JPEG or plain text.";
    }
    if "answered 4" in low {
        return "The AI couldn't work with this. If it's a file, check that it opens, then try "
            "again.";
    }
    return "The AI didn't answer properly. Nothing is lost, so try again.";
}
