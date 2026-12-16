def without_keys {
    for name in ["OPENAI_API_KEY", "JAC_LLM_KEY", "JAC_LLM_ADDRESS"] {
        if name in os.environ {
            del os.environ[name];
        }
    }
}

def refusal -> str {
    try {
        check_key();
    } except ModelTrouble as e {
        return str(e);
    }
    return "";
}

test "no key and no local server is said before anything is sent" {
    without_keys();
    assert refusal().startswith("no API key");
    os.environ["JAC_LLM_ADDRESS"] = "http://127.0.0.1:11434/v1";
    assert refusal() == "";
    without_keys();
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert refusal() == "";
}

test "a refusal by the API says whether the key is missing or wrong" {
    without_keys();
    assert model_trouble("the model's API answered 401: no auth").startswith("no API key");
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert model_trouble("the model's API answered 401: bad").startswith("the API key was refused");
    assert model_trouble("the model's API answered 403: no").startswith("the API key was refused");
}

test "each other failure has its own line" {
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert "can't be reached at the OpenAI API"
        in model_trouble("the model's API can't be reached: timed out");
    os.environ["JAC_LLM_ADDRESS"] = "http://127.0.0.1:9/v1";
    assert "can't be reached at http://127.0.0.1:9/v1"
        in model_trouble("the model's API can't be reached: refused");
    assert "did not fit" in model_trouble("f: the model's reply doesn't fit its result (x): y");
    assert "check the model setting"
        in model_trouble("the model's API answered 404: {\"error\": 1}");
    assert "429" in model_trouble("the model's API answered 429: slow down");
    assert model_trouble("the model's API answered 500: boom\nline two")
        == "the model's API refused the request (status 500)";
    assert model_trouble("something odd\nwith detail").startswith(
        "the model can't be used: something odd"
    );
}
