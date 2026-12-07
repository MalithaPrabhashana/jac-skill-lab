import os;
import sys;

node Summary {
    has title: str,
        key_points: list[str],
        sentiment: str;
}

def:protect summarize(text: str) -> Summary | None {
    if not text.strip() {
        return None;
    }

    sys.path.insert(0, ".");
    import lib.summarizer;

    result: dict[str, any] = lib.summarizer.summarize_text(text.strip());

    summary = Summary(
        title=result["title"],
        key_points=result["key_points"],
        sentiment=result["sentiment"]
    );
    return root ++> summary;
}

def:protect list_summaries -> list[Summary] {
    return [root -->][?:Summary];
}

def:protect remove_summary(summary_id: str) -> bool {
    for s in [root -->][?:Summary] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}

walker:protect AllSummaries {
    has reports: list[Summary] = [];
    can start with Root entry { visit [-->][?:Summary]; }
    can each with Summary entry { report here; }
}
