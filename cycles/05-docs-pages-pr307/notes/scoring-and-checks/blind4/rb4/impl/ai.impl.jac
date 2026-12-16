impl model_address -> str {
    return os.environ.get("JAC_LLM_ADDRESS", "").strip();
}

impl has_key -> bool {
    return bool(
        os.environ.get("OPENAI_API_KEY", "").strip() or os.environ.get("JAC_LLM_KEY", "").strip()
    );
}

impl ensure_model {
    if not model_address() and not has_key() {
        raise ModelUnusable(
            "no key: set OPENAI_API_KEY, or JAC_LLM_ADDRESS for a local OpenAI-compatible server"
        );
    }
}

impl api_message(text: str) -> str {
    at = text.find("{");
    if at >= 0 {
        try {
            body = json.loads(text[at:]);
            if isinstance(body, dict) and isinstance(body.get("error"), dict) {
                return str(body["error"].get("message", "")).strip();
            }
        } except ValueError {}
    }
    return " ".join(text.split())[:200];
}

impl model_problem(e: Exception) -> ModelUnusable {
    text = str(e);
    if isinstance(e, CodecError) or "doesn't fit" in text {
        return ModelUnusable(
            "a reply that does not fit: the model's answer was not in the form Receiptbox asked for"
        );
    }
    found = re.search(r"answered (\d{3})", text);
    if found {
        status = int(found.group(1));
        detail = api_message(text);
        if status == 401 and ("provide an API key" in detail or not has_key()) {
            return ModelUnusable(
                "no key: set OPENAI_API_KEY, or JAC_LLM_ADDRESS for a local OpenAI-compatible "
                "server",
            );
        }
        if status in [401, 403] {
            return ModelUnusable(f"a wrong key: the model's API refused it ({detail})");
        }
        return ModelUnusable(f"the model's API refused the request ({status}: {detail})");
    }
    if "can't be reached" in text or "timed out" in text.lower() {
        where = model_address() or "api.openai.com";
        why = text.split(": ", 1)[-1].strip("<>");
        return ModelUnusable(f"no network: {where} can't be reached ({why})");
    }
    return ModelUnusable(" ".join(text.split()));
}
