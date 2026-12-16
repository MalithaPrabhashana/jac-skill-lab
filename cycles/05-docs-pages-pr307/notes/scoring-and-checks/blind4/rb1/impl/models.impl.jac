impl StandIn.invoke(call: ByCall) -> any {
    self.asked.append(call);
    if self.failure != "" {
        raise ByError(self.failure);
    }
    if not self.answers {
        raise ByError(f"{call.name}: the stand-in has no answer left");
    }
    return call.decode(self.answers.pop(0));
}

impl StandIn.stream(call: ByCall) -> Iterator[ByEvent] {
    self.asked.append(call);
    if self.failure != "" {
        raise ByError(self.failure);
    }
    steps: list[Step] = self.turns.pop(0) if self.turns else [];
    said = "";
    for s in steps {
        if s.tool != "" {
            yield ByEvent(kind=ByEventKind.TOOL_CALL, tool=s.tool, args=s.args);
            shown = [t for t in self.tools if t.name == s.tool][0].call(s.args);
            got = str(shown.value);
            self.results.append(got);
            yield ByEvent(kind=ByEventKind.TOOL_RESULT, tool=s.tool, result=got);
        } else {
            said += s.text;
            yield ByEvent(kind=ByEventKind.TEXT, text=s.text);
        }
    }
    self.conversation.append(
        Message(role="user", parts=[Part(kind=PartKind.TEXT, text=str(call.args))])
    );
    self.conversation.append(
        Message(role="assistant", parts=[Part(kind=PartKind.TEXT, text=said)])
    );
    yield ByEvent(kind=ByEventKind.DONE, text=said, ended=ByEnd.ANSWERED);
}

impl use_stand_in(s: StandIn | None) {
    stand_in = s;
}

impl answerer -> dyn By {
    if stand_in is not None {
        return stand_in;
    }
    return llm();
}

impl talker(tools: list[ByTool], conversation: list[Message]) -> dyn ByStreams {
    if stand_in is not None {
        stand_in.tools = tools;
        stand_in.conversation = conversation;
        return stand_in;
    }
    return llm(tools=tools, conversation=conversation);
}

impl model_address -> str {
    return os.environ.get("JAC_LLM_ADDRESS", "") or "https://api.openai.com/v1";
}

impl model_problem -> str {
    if stand_in is not None {
        return "";
    }
    has_key = os.environ.get("OPENAI_API_KEY", "") != "" or os.environ.get("JAC_LLM_KEY", "") != "";
    if not has_key and os.environ.get("JAC_LLM_ADDRESS", "") == "" {
        return "no key: OPENAI_API_KEY is not set (or set JAC_LLM_ADDRESS to a local "
            "OpenAI-compatible server)";
    }
    return "";
}

impl trouble(e: Exception) -> str {
    text = str(e);
    first = text.strip().split("\n")[0];
    if isinstance(e, CodecError) or "doesn't fit" in text {
        return "a reply that does not fit: the model's answer was not in the form asked for";
    }
    if "can't be reached" in text {
        return f"no network: the model's API at {model_address()} can't be reached";
    }
    if "answered 401" in text or "answered 403" in text {
        if "didn't provide an API key" in text {
            return "no key: OPENAI_API_KEY is not set";
        }
        return "wrong key: the model's API refused the key in OPENAI_API_KEY";
    }
    if "answered 404" in text {
        return "the model asked for is not served: set JAC_LLM_MODEL to one the key can use";
    }
    if "answered 429" in text {
        return "the model's API is refusing requests for now (rate limit or no quota left)";
    }
    if "timed out" in text.lower() {
        return f"no network: the model's API at {model_address()} did not answer in time";
    }
    return f"the model's API failed: {api_message(text) or first[:160]}";
}

impl api_message(text: str) -> str {
    at = text.find("{");
    if at < 0 {
        return "";
    }
    try {
        body: any = json.loads(text[at:]);
        return " ".join(str(body["error"]["message"]).split());
    } except Exception {
        return "";
    }
}

impl photo_refused(e: Exception) -> bool {
    text = str(e);
    return "image_parse_error" in text or "unsupported image" in text or "invalid_image" in text;
}
