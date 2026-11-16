import from jaclang.byllm.lib { MockLLM }

obj Verdict {
    has abusive: bool;
    has reason: str;
}
sem Verdict.abusive = "True if the comment is abusive, otherwise false.";
sem Verdict.reason = "Short reason, under 15 words.";

glob llm = MockLLM(outputs=[
    Verdict(abusive=False, reason="Friendly, on-topic comment."),
    Verdict(abusive=True, reason="Contains personal insults."),
    Verdict(abusive=False, reason="Reasonable disagreement, no insults.")
]);

node Comment {
    has author: str;
    has text: str;
    has hidden: bool = False;
    has reason: str = "";
}

edge Reply: Comment --> Comment {
    has at: int;
}

def reply(parent: Comment, child: Comment, at: int) -> None {
    parent +>:Reply(at=at):+> child;
}

def judge(text: str) -> Verdict by llm();
sem judge = "Decide whether a forum comment is abusive.";
sem judge.text = "The forum comment text to evaluate.";

walker Moderate {
    has hidden_authors: list[str] = [];

    can on_comment with Comment entry {
        if here.hidden {
            return;
        }
        verdict = judge(here.text);
        if verdict.abusive {
            here.hidden = True;
            here.reason = verdict.reason;
            self.hidden_authors.append(here.author);
        } else {
            visit [here ->:Reply:->];
        }
    }
}

def moderate(top: Comment) -> list[str] {
    result = top spawn Moderate();
    return sorted(result.hidden_authors);
}

def visible_count(top: Comment) -> int {
    if top.hidden {
        return 0;
    }
    count = 1;
    for child in [top ->:Reply:->] {
        count += visible_count(child);
    }
    return count;
}

def path_to_top(c: Comment) -> list[str] {
    authors = [c.author];
    cur = c;
    parents = [cur <-:Reply:<-];
    while len(parents) > 0 {
        cur = parents[0];
        authors.append(cur.author);
        parents = [cur <-:Reply:<-];
    }
    return authors;
}

def late_replies(c: Comment, after: int) -> list[str] {
    children = [c ->:Reply:at > after:->];
    authors = [child.author for child in children];
    return sorted(authors);
}

with entry:__main__ {
    top = Comment(author="alice", text="Great point, thanks for sharing!");
    b = Comment(author="bob", text="You are an idiot for thinking that.");
    c = Comment(author="carol", text="I disagree but I see your point.");
    d = Comment(author="dave", text="Interesting take, I hadn't considered that.");

    reply(top, b, 1);
    reply(top, d, 10);
    reply(b, c, 5);

    hidden = moderate(top);
    print("Hidden authors:", hidden);
    print("Visible count:", visible_count(top));
    print("Path to top from c:", path_to_top(c));
    print("Late replies to top after minute 2:", late_replies(top, 2));
}
