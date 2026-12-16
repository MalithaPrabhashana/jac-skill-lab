import os;
import from stdjac { ByError }

def no_model_settings {
    for name in ["OPENAI_API_KEY", "JAC_LLM_KEY", "JAC_LLM_ADDRESS"] {
        if name in os.environ {
            del os.environ[name];
        }
    }
}

test "without a key or a local server the model can't be used" {
    no_model_settings();
    assert model_problem().startswith("no key:");
}

test "a key, or a local server, is enough to try" {
    no_model_settings();
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert model_problem() == "";
    no_model_settings();
    os.environ["JAC_LLM_ADDRESS"] = "http://127.0.0.1:11434/v1";
    assert model_problem() == "";
    assert model_address() == "http://127.0.0.1:11434/v1";
}

test "a stand-in needs no key" {
    no_model_settings();
    use_stand_in(StandIn());
    assert model_problem() == "";
}

test "each failure of the model is named in one line" {
    no_model_settings();
    cases = [
        (
            "the model's API answered 401: {\"error\": {\"message\": \"You didn't provide an API "
            "key.\"}}",
            "no key:",
        ),
        (
            "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key provided: "
            "sk-x.\"}}",
            "wrong key:",
        ),
        (
            "the model's API can't be reached: <urlopen error [Errno 8] nodename nor servname>",
            "no network:",
        ),
        ("read_receipt: the model's reply doesn't fit its result", "a reply that does not fit:"),
        (
            "the model's API answered 404: {\"error\": {\"message\": \"The model `x` does not "
            "exist.\"}}",
            "the model asked for is not served",
        ),
        (
            "the model's API answered 429: {\"error\": {\"message\": \"Rate limit.\"}}",
            "the model's API is refusing",
        ),
        (
            "the model's API answered 500: {\n"
            "  \"error\": {\n"
            "    \"message\": \"Server   broke.\"\n"
            "  }\n"
            "}",
            "the model's API failed: Server broke.",
        ),
    ];
    for (text, start) in cases {
        said = trouble(ByError(text));
        assert said.startswith(start), f"{text!r} gave {said!r}";
        assert "\n" not in said;
    }
}

test "a photo the model's API cannot open is told apart" {
    bad = ByError(
        "the model's API answered 400: {\"error\": {\"message\": \"You uploaded an unsupported "
        "image.\", \"code\": \"image_parse_error\"}}",
    );
    assert photo_refused(bad);
    assert not photo_refused(ByError("the model's API can't be reached"));
}
