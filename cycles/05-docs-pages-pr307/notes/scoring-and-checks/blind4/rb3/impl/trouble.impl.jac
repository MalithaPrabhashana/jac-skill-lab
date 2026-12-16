impl has_key -> bool {
    return bool(os.environ.get("OPENAI_API_KEY", "") or os.environ.get("JAC_LLM_KEY", ""));
}

impl local_server -> str {
    return os.environ.get("JAC_LLM_ADDRESS", "");
}

impl check_key {
    if not has_key() and not local_server() {
        raise ModelTrouble(
            "no API key: set OPENAI_API_KEY, or set JAC_LLM_ADDRESS to a local OpenAI-compatible "
            "server",
        );
    }
}

impl status_of(message: str) -> int {
    m = re.search(r"answered (\d+)", message);
    if m is None {
        return 0;
    }
    return int(m.group(1));
}

impl model_trouble(message: str) -> str {
    first = message.strip().split("\n")[0];
    if "can't be reached" in first {
        reason = first.split("can't be reached:")[-1].strip();
        where = local_server() or "the OpenAI API";
        return f"the model can't be reached at {where}: no network, or the server is down "
            f"({reason})";
    }
    status = status_of(first);
    if status in (401, 403) {
        if not has_key() {
            return "no API key: the model's server wants one; set OPENAI_API_KEY";
        }
        return f"the API key was refused (status {status}): check OPENAI_API_KEY";
    }
    if "doesn't fit" in first or "declined" in first or "CodecError" in first {
        return "the model's reply did not fit what was asked: try again, or try another model";
    }
    if status == 404 {
        return "the model's server does not know that model (status 404): check the model setting";
    }
    if status == 429 {
        return "the model's API refused for now (status 429): too many requests, or the account "
            "has no credit left";
    }
    if status > 0 {
        return f"the model's API refused the request (status {status})";
    }
    return f"the model can't be used: {first[:200]}";
}
