def said(text: str) -> str {
    return trouble(ByError(text));
}

test "no key, set or not" {
    os.environ.pop("OPENAI_API_KEY", None);
    os.environ.pop("JAC_LLM_KEY", None);
    os.environ.pop("JAC_LLM_ADDRESS", None);
    assert key_missing();
    os.environ["JAC_LLM_ADDRESS"] = "http://127.0.0.1:11434/v1";
    assert not key_missing();
    os.environ.pop("JAC_LLM_ADDRESS", None);
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert not key_missing();
    assert said("OPENAI_API_KEY isn't set").startswith("no API key");
    assert said(
        "the model's API answered 401: {\"error\": {\"message\": \"You didn't provide an API "
        "key.\"}}",
    ).startswith("no API key");
}

test "a wrong key, no network, a reply that does not fit" {
    assert said(
        "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key provided\", "
        "\"code\": \"invalid_api_key\"}}",
    ).startswith("the API key was refused (a wrong key)");
    assert said("the model's API can't be reached: timed out").startswith("no network");
    assert said("read_receipt: the model's reply doesn't fit its result (lines): {}").startswith(
        "the model's reply did not fit"
    );
    assert trouble(CodecError(".lines: expected a list")).startswith(
        "the model's reply did not fit"
    );
}

test "other refusals quote the API's own message, in one line" {
    os.environ["JAC_LLM_MODEL"] = "gpt-old";
    text = said(
        "the model's API answered 404: {\n"
        " \"error\": {\n"
        "  \"message\": \"The model `gpt-old` does not exist\",\n"
        "  \"code\": \"model_not_found\"\n"
        " }\n"
        "}",
    );
    assert text
        == "the model 'gpt-old' can't be used: The model `gpt-old` does not exist (set "
            "JAC_LLM_MODEL to another)";
    assert "\n" not in said("the model's API answered 500: oops\nmore\nlines");
    assert said("the model's API answered 429: {\"error\": {\"message\": \"Rate limit\"}}")
        == "the model's API refused for rate or quota: Rate limit";
}
