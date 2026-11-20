import from jaclang.byllm.lib { MockLLM }
import from store { NoteSummary, add_note, list_notes, get_note, delete_note, link, unlink, related }
import ai;
import from ai { Insight, note_insight, ask, find_notes }

test "notes crud and links" {
    a: NoteSummary | None = add_note("Alpha", "First note body");
    b: NoteSummary | None = add_note("Beta", "Second note body");
    assert a is not None;
    assert b is not None;

    dup = add_note("alpha", "duplicate");
    assert dup is None;

    blank = add_note("   ", "x");
    assert blank is None;

    names = [n.title for n in list_notes()];
    assert names == ["Alpha", "Beta"];

    ok = link(a.id, b.id);
    assert ok;
    again = link(a.id, b.id);
    assert not again;
    same = link(a.id, a.id);
    assert not same;

    view = get_note(a.id);
    assert view is not None;
    assert [n.title for n in view.links_out] == ["Beta"];

    view_b = get_note(b.id);
    assert view_b is not None;
    assert [n.title for n in view_b.backlinks] == ["Alpha"];

    rel = related(a.id, 2);
    assert rel == ["Beta"];

    u_ok = unlink(a.id, b.id);
    assert u_ok;
    u_again = unlink(a.id, b.id);
    assert not u_again;

    deleted = delete_note(a.id);
    assert deleted;
    deleted_again = delete_note(a.id);
    assert not deleted_again;
}

test "find_notes" {
    add_note("Shopping", "buy milk and eggs");
    add_note("Work", "finish the MILK report");
    titles = find_notes("milk");
    assert titles == ["Shopping", "Work"];
}

test "note_insight" {
    ai.insight_llm.outputs = [Insight(summary="A demo summary.", tags=["demo", "notes"])];
    n = add_note("Insighted", "some body text");
    assert n is not None;
    insight = note_insight(n.id);
    assert insight is not None;
    assert insight.summary == "A demo summary.";
    assert insight.tags == ["demo", "notes"];

    none_insight = note_insight("not-a-real-id");
    assert none_insight is None;
}

test "ask" {
    ai.ask_llm.outputs = ["A demo answer."];
    answer = ask("What notes do I have?");
    assert answer == "A demo answer.";
}
