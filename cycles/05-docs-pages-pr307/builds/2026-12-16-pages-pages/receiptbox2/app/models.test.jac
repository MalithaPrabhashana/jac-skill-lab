import from stdjac { ByError }

def saved_env -> dict[str, str] {
    kept: dict[str, str] = {};
    for name in ["OPENAI_API_KEY", "JAC_LLM_KEY", "JAC_LLM_ADDRESS"] {
        if name in os.environ {
            kept[name] = os.environ[name];
            del os.environ[name];
        }
    }
    return kept;
}

def restore_env(kept: dict[str, str]) {
    for name in ["OPENAI_API_KEY", "JAC_LLM_KEY", "JAC_LLM_ADDRESS"] {
        if name in os.environ {
            del os.environ[name];
        }
    }
    for (name, value) in kept.items() {
        os.environ[name] = value;
    }
    MODEL = "";
}

test "no key is said before anything is asked" {
    kept = saved_env();
    try {
        model_ready();
        assert False;
    } except ModelError as e {
        assert e.kind == "no key" and "OPENAI_API_KEY" in str(e);
    } finally {
        restore_env(kept);
    }
}

test "a key, or a local server, is enough" {
    kept = saved_env();
    try {
        os.environ["OPENAI_API_KEY"] = "sk-test";
        model_ready();
        del os.environ["OPENAI_API_KEY"];
        use_model("llama3.2", "http://localhost:11434/v1");
        model_ready();
        assert MODEL == "llama3.2" and os.environ["JAC_LLM_ADDRESS"] == "http://localhost:11434/v1";
    } finally {
        restore_env(kept);
    }
}

test "the OpenAI key is not sent to a local server" {
    kept = saved_env();
    try {
        os.environ["OPENAI_API_KEY"] = "sk-test";
        use_model("", "http://localhost:8080/v1");
        assert "OPENAI_API_KEY" not in os.environ;
    } finally {
        restore_env(kept);
    }
}

test "each way a model fails has its name, in one line" {
    cases = [
        (
            "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key "
            "provided\"}}",
            "wrong key",
        ),
        ("the model's API answered 403: forbidden", "wrong key"),
        (
            "the model's API can't be reached: <urlopen error [Errno 8] nodename nor servname "
            "provided>",
            "no network",
        ),
        ("the model's API can't be reached: timed out", "no network"),
        (
            "read_receipt: the model's reply doesn't fit its result (.lines): not json",
            "a reply that does not fit",
        ),
        ("chat: the model declined this request", "a reply that does not fit"),
        (
            "the model's API answered 404: {\n"
            "  \"error\": {\n"
            "    \"message\": \"The model `x` does not exist\"\n"
            "  }\n"
            "}",
            "the request was refused",
        ),
    ];
    for (text, kind) in cases {
        e = model_error(ByError(text));
        assert e.kind == kind, f"{text} gave {e.kind}";
        assert "\n" not in str(e);
    }
    assert "The model `x` does not exist" in str(model_error(ByError(cases[-1][0])));
}
