import from transit { Stop, Link, Reach, connect, reachable, max_zone, travel_time }
import from transit.stops { Stop as InnerStop }
import from transit.links { Link as InnerLink }
import from transit.routes { reachable as inner_reachable }

# An edge type the student never sees; it must not be followed.
edge Closed: Stop --> Stop {}

test "barrel names are the inner objects" {
    assert Stop is InnerStop;
    assert Link is InnerLink;
    assert reachable is inner_reachable;
}

test "chain is reachable in alphabetical order" {
    a = Stop(name="a", zone=1);
    c = Stop(name="c", zone=1);
    b = Stop(name="b", zone=1);
    connect(a, c, 1);
    connect(c, b, 1);
    assert reachable(a) == ["b", "c"];
}

test "isolated stop reaches nothing" {
    a = Stop(name="a", zone=1);
    assert reachable(a) == [];
}

test "cycle ends and excludes start" {
    a = Stop(name="a", zone=1);
    b = Stop(name="b", zone=1);
    c = Stop(name="c", zone=1);
    connect(a, b, 1);
    connect(b, c, 1);
    connect(c, a, 1);
    assert reachable(a) == ["b", "c"];
}

test "links are one way" {
    a = Stop(name="a", zone=1);
    b = Stop(name="b", zone=1);
    connect(b, a, 2);
    assert reachable(a) == [];
    assert reachable(b) == ["a"];
}

test "other edge types are ignored" {
    a = Stop(name="a", zone=1);
    b = Stop(name="b", zone=1);
    x = Stop(name="x", zone=9);
    connect(a, b, 1);
    a +>:Closed:+> x;
    b +>:Closed:+> x;
    assert reachable(a) == ["b"];
    assert max_zone(a) == 1;
}

test "connect creates a Link with minutes" {
    a = Stop(name="a", zone=1);
    b = Stop(name="b", zone=1);
    connect(a, b, 7);
    es = [edge a ->:Link:-> b];
    assert len(es) == 1;
    assert es[0].minutes == 7;
}

test "max zone includes start and reached stops" {
    a = Stop(name="a", zone=4);
    b = Stop(name="b", zone=2);
    c = Stop(name="c", zone=6);
    d = Stop(name="d", zone=9);
    connect(a, b, 1);
    connect(b, c, 1);
    connect(d, a, 1);
    assert max_zone(a) == 6;
    assert max_zone(c) == 6;
    assert max_zone(d) == 9;
}

test "travel time sums the links along the path" {
    a = Stop(name="a", zone=1);
    b = Stop(name="b", zone=1);
    c = Stop(name="c", zone=1);
    connect(a, b, 4);
    connect(b, c, 6);
    assert travel_time([a, b, c]) == 10;
    assert travel_time([a]) == 0;
    assert travel_time([]) == 0;
}

test "travel time raises on a missing or reversed link" {
    a = Stop(name="a", zone=1);
    b = Stop(name="b", zone=1);
    c = Stop(name="c", zone=1);
    connect(a, b, 4);
    raised = False;
    try {
        travel_time([b, a]);
    } except ValueError {
        raised = True;
    }
    assert raised;
    raised2 = False;
    try {
        travel_time([a, c]);
    } except ValueError {
        raised2 = True;
    }
    assert raised2;
}

test "Reach is a walker that can be spawned" {
    a = Stop(name="a", zone=1);
    b = Stop(name="b", zone=1);
    connect(a, b, 1);
    a spawn Reach();
    assert reachable(a) == ["b"];
}
