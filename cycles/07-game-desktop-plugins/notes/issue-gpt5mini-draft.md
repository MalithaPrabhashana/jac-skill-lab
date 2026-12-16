The openai plugin's default model is `gpt-5-mini`, which OpenAI has retired. A program that doesn't set `[llm] model` gets a 404 on its first `by llm()` call:

```text
draft_from_text: the model's API answered 404: {
    "error": {
        "message": "The model `gpt-5-mini` has been deprecated, learn more here: https://platform.openai.com/docs/deprecations",
        "type": "invalid_request_error",
        "param": null,
        "code": "model_not_found"
    }
}
```

In our agent build runs (neojac 0.6.7 to 0.6.15, 129 builds) 46 hit this. Every one of them got past it the same way: it listed the models its key can use and set one in `jac.toml`, 45 of them `model = "gpt-5.4-mini"`. It costs each build a few turns, and an app shipped on the default stops working with no change of its own.

The default is in [abstractions/llm/openai/model.jac](https://github.com/jaseci-labs/neojac/blob/main/abstractions/llm/openai/model.jac#L35), and the settings table in `docs/language/llm.md` repeats it. I can send the one-line change with the docs row, if `gpt-5.4-mini` is the model you want as the default.
