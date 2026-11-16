import main;
import from jaclang.byllm.lib { MockLLM }
import from main { Field, Paper, cite, classify, tag_from, in_field, cited_by, recent_refs }

def mock(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    main.llm = m;
    return m;
}

test "recent refs filter on the citation year" {
    a = Paper(title="a", abstract=""); b = Paper(title="b", abstract=""); c = Paper(title="c", abstract=""); d = Paper(title="d", abstract="");
    cite(a, c, 2021); cite(a, b, 2019); cite(a, d, 2023); cite(b, a, 2024);
    assert recent_refs(a, 2021) == ["c", "d"];
    assert recent_refs(a, 2030) == [];
}

test "cited_by follows citations backwards" {
    p = Paper(title="p", abstract=""); x = Paper(title="x", abstract=""); y = Paper(title="y", abstract="");
    cite(y, p, 2020); cite(x, p, 2021); cite(p, x, 2022);
    assert cited_by(p) == ["x", "y"];
    assert cited_by(y) == [];
}

test "classify is described and gets the abstract" {
    m = mock([Field.PHYSICS]);
    assert classify("ibis-abstract-91") == Field.PHYSICS;
    sent = str(m.seen[0]);
    assert "Pick the research field of a paper from its abstract" in sent;
    assert "ibis-abstract-91" in sent;
}

test "tag_from tags every reachable paper once" {
    a = Paper(title="a", abstract="abs-alpha"); b = Paper(title="b", abstract="abs-beta");
    c = Paper(title="c", abstract="abs-gamma"); d = Paper(title="d", abstract="abs-delta");
    cite(a, b, 2020); cite(a, c, 2020); cite(b, d, 2020); cite(c, d, 2020);
    m = mock([Field.BIOLOGY, Field.BIOLOGY, Field.PHYSICS, Field.COMPUTING]);
    assert tag_from(a) == 4;
    assert m.exhausted() and len(m.seen) == 4;
    sent = str(m.seen);
    assert "abs-alpha" in sent and "abs-beta" in sent and "abs-gamma" in sent and "abs-delta" in sent;
    assert len(in_field(a, Field.BIOLOGY)) == 2;
    assert len(in_field(a, Field.PHYSICS)) == 1;
}

test "tag_from survives citation loops" {
    a = Paper(title="a", abstract="1"); b = Paper(title="b", abstract="2"); c = Paper(title="c", abstract="3");
    cite(a, b, 2020); cite(b, c, 2020); cite(c, a, 2020); cite(c, c, 2020);
    m = mock([Field.OTHER, Field.OTHER, Field.OTHER]);
    assert tag_from(a) == 3;
    assert m.exhausted();
    assert in_field(b, Field.OTHER) == ["a", "b", "c"];
}

test "tagged papers are skipped but walked through" {
    a = Paper(title="a", abstract="1", field=Field.PHYSICS);
    b = Paper(title="b", abstract="2", field=Field.PHYSICS);
    c = Paper(title="c", abstract="heron-only-untagged");
    cite(a, b, 2020); cite(b, c, 2020);
    m = mock([Field.BIOLOGY]);
    assert tag_from(a) == 1;
    assert len(m.seen) == 1 and "heron-only-untagged" in str(m.seen[0]);
    assert c.field == Field.BIOLOGY;
    assert in_field(a, Field.PHYSICS) == ["a", "b"];
}

test "papers that only cite start are left alone" {
    s = Paper(title="s", abstract="1"); citing = Paper(title="citing", abstract="2"); t = Paper(title="t", abstract="3");
    cite(citing, s, 2020); cite(s, t, 2020);
    m = mock([Field.COMPUTING, Field.COMPUTING]);
    assert tag_from(s) == 2;
    assert citing.field is None;
}

test "in_field does not call the model" {
    a = Paper(title="a", abstract="1", field=Field.COMPUTING); b = Paper(title="b", abstract="2");
    cite(a, b, 2020);
    m = mock([]);
    assert in_field(a, Field.COMPUTING) == ["a"];
    assert in_field(a, Field.BIOLOGY) == [];
    assert len(m.seen) == 0;
}
