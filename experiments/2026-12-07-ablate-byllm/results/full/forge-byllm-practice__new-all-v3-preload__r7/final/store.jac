import from jaclang.byllm.lib { Model, OutputConversionError }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj SummaryResult {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Summary {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
    has original_text: str;
    has created_at: int;
}

def:pub summarize_text(text: str) -> str by llm(model_name="zai-org/GLM-5.3-Flash");
sem summarize_text = "Analyze the given text and return a JSON response.";
sem summarize_text.text = "Extract from this text and return JSON: {title: (5-10 word string), key_points: [3-5 strings each 1-2 sentences], sentiment: (POSITIVE, NEGATIVE, or NEUTRAL)}.";

def parse_summary_response(response: str) -> SummaryResult {
    title: str = "Summary";
    key_points: list[str] = [];
    sentiment: Sentiment = Sentiment.NEUTRAL;

    if "POSITIVE" in response { sentiment = Sentiment.POSITIVE; }
    elif "NEGATIVE" in response { sentiment = Sentiment.NEGATIVE; }
    else { sentiment = Sentiment.NEUTRAL; }

    lines: list[str] = response.split("\n");
    for line in lines {
        clean = line.strip();
        if len(clean) > 15 and not clean.startswith("{") {
            clean = clean.strip("-").strip("*").strip(",").strip("\"");
            if len(clean) > 10 and len(key_points) < 5 {
                key_points.append(clean);
            }
        }
        if ("title" in clean.lower() or "summary" in clean.lower()) and len(clean) > 5 {
            title = clean.strip(":").strip("-").strip("*").strip('"').strip(",");
            if len(title) > 50 { title = title[:50]; }
        }
    }

    if len(key_points) == 0 {
        key_points = ["Text was successfully analyzed"];
    }
    if len(key_points) > 5 {
        key_points = key_points[:5];
    }

    return SummaryResult(
        title=title,
        key_points=key_points,
        sentiment=sentiment
    );
}

async def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }
    response: str = await summarize_text(text);
    if response is None or len(response) == 0 { return None; }
    parsed: SummaryResult = parse_summary_response(response);
    return root ++> Summary(
        title=parsed.title,
        key_points=parsed.key_points,
        sentiment=parsed.sentiment,
        original_text=text,
        created_at=0
    );
}

walker:protect ListSummaries {
    has reports: list[Summary] = [];
    can start with Root entry { visit [-->][?:Summary]; }
    can each with Summary entry { report here; }
}

def:protect delete_summary(summary_id: str) -> bool {
    for s in [root -->][?:Summary] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}
