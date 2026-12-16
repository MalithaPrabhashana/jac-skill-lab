impl key_missing -> bool {
    if os.environ.get("JAC_LLM_ADDRESS", "") {
        return False;
    }
    return not (os.environ.get("OPENAI_API_KEY", "") or os.environ.get("JAC_LLM_KEY", ""));
}

impl model_name -> str {
    picked = os.environ.get("JAC_LLM_MODEL", "");
    return f"'{picked}'" if picked else "jac.toml names";
}

impl api_message(text: str) -> str {
    at = text.find("{");
    if at < 0 {
        return one_line(text, 160);
    }
    try {
        body: dict[str, any] = json.loads(text[at:]);
        err = body.get("error", body);
        if isinstance(err, dict) and err.get("message") {
            return one_line(str(err["message"]), 160);
        }
    } except ValueError {}
    return one_line(text, 160);
}

impl one_line(text: str, most: int = 200) -> str {
    flat = " ".join(text.split());
    return flat if len(flat) <= most else flat[:most - 3] + "...";
}

impl trouble(e: Exception) -> str {
    text = str(e);
    if os.environ.get("RECEIPTBOX_DEBUG", "") {
        print("receiptbox: debug: " + one_line(text, 2000), file=sys.stderr);
    }
    low = text.lower();
    if isinstance(e, CodecError) or "doesn't fit" in low {
        return "the model's reply did not fit what was asked for: " + one_line(text, 160);
    }
    if "declined" in low {
        return "the model declined to answer: " + one_line(text, 160);
    }
    if "isn't set" in low or "didn't provide an api key" in low or "missing bearer" in low {
        return "no API key: set OPENAI_API_KEY to an OpenAI key, or JAC_LLM_ADDRESS to a local "
            "OpenAI-compatible server";
    }
    if "answered 401" in low or "answered 403" in low or "invalid_api_key" in low {
        return "the API key was refused (a wrong key): check OPENAI_API_KEY";
    }
    if "can't be reached" in low {
        where = os.environ.get("JAC_LLM_ADDRESS", "") or "OpenAI's API";
        return f"no network: {where} can't be reached ("
            + one_line(text.split("reached:")[-1], 120)
            + ")";
    }
    if "answered 404" in low and "model" in low {
        return f"the model {model_name()} can't be used: "
            + api_message(text)
            + " (set JAC_LLM_MODEL to another)";
    }
    if "answered 429" in low {
        return "the model's API refused for rate or quota: " + api_message(text);
    }
    if "answered" in low {
        return "the model's API refused the request: " + api_message(text);
    }
    return "the model can't be used: " + one_line(text, 160);
}
