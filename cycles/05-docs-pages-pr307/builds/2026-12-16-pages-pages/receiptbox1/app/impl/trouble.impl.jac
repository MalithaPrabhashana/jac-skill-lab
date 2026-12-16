impl has_key -> bool {
    return bool(
        os.environ.get("OPENAI_API_KEY", "").strip() or os.environ.get("JAC_LLM_KEY", "").strip()
    );
}

impl api_message(text: str) -> str {
    found = re.search(r'"message"\s*:\s*"((?:[^"\\]|\\.)*)"', text);
    if found is None {
        return "";
    }
    return found.group(1).replace('\\"', '"');
}

impl explain(text: str) -> str {
    first = text.strip().split("\n")[0];
    if "isn't set" in text {
        return "no API key: set OPENAI_API_KEY to an OpenAI key, or JAC_LLM_ADDRESS to a local "
            "server";
    }
    status = re.search(r"API answered (\d+)", text);
    if status is not None {
        code = int(status.group(1));
        said = api_message(text);
        if code in [401, 403] {
            if not has_key() {
                return "no API key: set OPENAI_API_KEY to an OpenAI key, or JAC_LLM_ADDRESS to a "
                    "local server";
            }
            return "wrong API key: the model's API refused the key in OPENAI_API_KEY";
        }
        if code == 404 {
            return f"the model is not there: {said or 'the API answered 404'} (set JAC_LLM_MODEL "
                f"to another)";
        }
        if code == 429 {
            return f"the model's API is refusing requests for now "
                f"(429){': ' + said if said else ''}";
        }
        return f"the model's API refused the request ({code}){': ' + said if said else ''}";
    }
    if "can't be reached" in text {
        reason = text.split("can't be reached:", 1)[-1].strip();
        return f"no network: the model's API can't be reached ({reason})";
    }
    if "doesn't fit" in text or "does not fit" in text {
        return "the model's reply does not fit what was asked";
    }
    if "declined" in text {
        return "the model declined to answer";
    }
    return f"the model failed: {first}";
}
