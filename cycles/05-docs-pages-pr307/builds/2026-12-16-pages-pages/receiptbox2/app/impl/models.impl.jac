impl ModelError.__str__ -> str {
    return f"the model can't be used: {self.kind}: {self.detail}";
}

impl use_model(model: str, server: str) {
    MODEL = model;
    if server != "" {
        os.environ["JAC_LLM_ADDRESS"] = server;
        if "OPENAI_API_KEY" in os.environ {
            del os.environ["OPENAI_API_KEY"];
        }
    }
}

impl model_ready {
    if os.environ.get("JAC_LLM_ADDRESS", "") != "" {
        return;
    }
    if os.environ.get("OPENAI_API_KEY", "") == "" and os.environ.get("JAC_LLM_KEY", "") == "" {
        raise ModelError(
            kind="no key",
            detail="OPENAI_API_KEY isn't set; set it to an OpenAI API key, or point receiptbox at "
                "a local server with `receiptbox config server URL`",
        );
    }
}

impl model_error(e: ByError) -> ModelError {
    text = str(e);
    answered = re.search(r"the model's API answered (\d+)", text);
    if answered is not None {
        status = int(answered.group(1));
        if status == 401 or status == 403 {
            return ModelError(
                kind="wrong key",
                detail=f"the model's API refused the key (status {status}); check OPENAI_API_KEY",
            );
        }
        return ModelError(
            kind="the request was refused",
            detail=f"the model's API answered status {status}: "
                f"{api_message(text[answered.end():].lstrip(': '))}",
        );
    }
    if "can't be reached" in text {
        address = os.environ.get("JAC_LLM_ADDRESS", "") or "https://api.openai.com/v1";
        reason = text.split("can't be reached:", 1)[-1].strip();
        return ModelError(
            kind="no network", detail=f"can't reach {address} ({first_line(reason, 80)})"
        );
    }
    if "doesn't fit" in text or "declined" in text {
        return ModelError(
            kind="a reply that does not fit",
            detail="the model's answer was not one receiptbox could use; try again, or another "
                "model",
        );
    }
    return ModelError(kind="it failed", detail=first_line(text));
}

impl first_line(text: str, most: int = 160) -> str {
    lines = text.strip().splitlines();
    line = lines[0] if len(lines) > 0 else "";
    return line if len(line) <= most else line[:most - 3] + "...";
}

impl api_message(body: str) -> str {
    try {
        parsed: any = json.loads(body);
        if isinstance(parsed, dict) and isinstance(parsed.get("error"), dict) {
            message: any = parsed["error"].get("message");
            if isinstance(message, str) {
                return first_line(message);
            }
        }
    } except ValueError {}
    return first_line(body);
}
