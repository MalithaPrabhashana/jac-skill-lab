import os;
import from stdjac { ByError }

def without_settings {
    for name in ["OPENAI_API_KEY", "JAC_LLM_KEY", "JAC_LLM_ADDRESS"] {
        if name in os.environ {
            del os.environ[name];
        }
    }
}

test "no key and no local server is said before the model is asked" {
    without_settings();
    try {
        ensure_model();
        assert False;
    } except ModelUnusable as e {
        assert str(e).startswith("no key");
    }
    os.environ["OPENAI_API_KEY"] = "  ";
    try {
        ensure_model();
        assert False;
    } except ModelUnusable as e {
        assert str(e).startswith("no key");
    }
}

test "a key, or a local server without one, is enough to ask" {
    without_settings();
    os.environ["OPENAI_API_KEY"] = "sk-test";
    ensure_model();
    without_settings();
    os.environ["JAC_LLM_ADDRESS"] = "http://127.0.0.1:11434/v1";
    ensure_model();
    without_settings();
}

test "a 401 is no key when none was sent, and a wrong key when one was" {
    without_settings();
    os.environ["JAC_LLM_ADDRESS"] = "http://127.0.0.1:8080/v1";
    refused = ByError("the model's API answered 401: {\"error\": {\"message\": \"Unauthorized\"}}");
    assert str(model_problem(refused)).startswith("no key");
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert str(model_problem(refused)) == "a wrong key: the model's API refused it (Unauthorized)";
    without_settings();
}

test "no network names where the model was looked for" {
    without_settings();
    gone = ByError("the model's API can't be reached: <urlopen error timed out>");
    assert str(model_problem(gone))
        == "no network: api.openai.com can't be reached (urlopen error timed out)";
    os.environ["JAC_LLM_ADDRESS"] = "http://127.0.0.1:9/v1";
    assert str(model_problem(gone)).startswith("no network: http://127.0.0.1:9/v1");
    without_settings();
}

test "a failure is said in one line" {
    many = ByError("something\nwent\n  wrong");
    assert str(model_problem(many)) == "something went wrong";
}
