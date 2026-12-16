glob WRONG_KEY: str = "the model's API answered 401: {\n"
    "  \"error\": {\n"
    "    \"message\": \"Incorrect API key provided: sk-wrong.\",\n"
    "    \"code\": \"invalid_api_key\"\n"
    "  }\n"
    "}";

test "no key: the anthropic wording, and a 401 with no key set" {
    assert explain("ANTHROPIC_API_KEY isn't set").startswith("no API key");
    os.environ.pop("OPENAI_API_KEY", None);
    os.environ.pop("JAC_LLM_KEY", None);
    assert explain(WRONG_KEY).startswith("no API key:");
}

test "a wrong key is a 401 with a key set" {
    os.environ["OPENAI_API_KEY"] = "sk-wrong";
    said = explain(WRONG_KEY);
    assert said.startswith("wrong API key"), said;
    assert "\n" not in said;
}

test "no network" {
    said = explain(
        "the model's API can't be reached: <urlopen error [Errno 61] Connection refused>"
    );
    assert said
        == "no network: the model's API can't be reached (<urlopen error [Errno 61] Connection "
            "refused>)";
    assert explain("the model's API can't be reached: timed out").startswith("no network");
}

test "a reply that does not fit" {
    said = explain(
        "read_photo: the model's reply doesn't fit its result (.date: expected a string): {}"
    );
    assert said == "the model's reply does not fit what was asked";
}

test "a model that is not there names it from the API's message" {
    said = explain(
        "the model's API answered 404: {\n"
        "    \"error\": {\n"
        "        \"message\": \"The model `gpt-x` does not exist or you do not have access to "
        "it.\"\n"
        "    }\n"
        "}",
    );
    assert said.startswith("the model is not there: The model `gpt-x` does not exist"), said;
}

test "anything else is one line" {
    said = explain("the model's API answered 500: oops\nmore\nlines");
    assert said == "the model's API refused the request (500)";
    assert explain("something odd\nhappened") == "the model failed: something odd";
    assert explain("ask: the model declined this request") == "the model declined to answer";
}
