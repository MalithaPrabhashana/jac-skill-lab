import os;
import threading;
import time;
import from common.contract { Host, Secret }

obj ScratchHost(Host) {
    has dir: str = "";

    def data_dir -> str {
        return self.dir if self.dir != "" else os.environ["NEOJAC_TEST_DIR"];
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

def opened(path: str = "shared.db") -> SharedLimits {
    l = SharedLimits(path=path);
    l.open(ScratchHost());
    return l;
}

def count_into(path: str, times: int, out: list[int]) {
    l = opened(path);
    for i in range(times) {
        out.append(l.consume("busy", "amy", 50, 60));
    }
}

test "the settings have defaults: the file is shared.db in the app's data directory" {
    l = SharedLimits();
    assert l.path == "shared.db";
    assert l.busy_seconds == 10.0;
    assert l.sweep_every == 1000;
    l.open(ScratchHost());
    assert os.path.exists(os.path.join(os.environ["NEOJAC_TEST_DIR"], "shared.db"));
}

test "uses within the limit wait nothing, and the next waits out the window" {
    l = opened();
    assert [l.consume("try", "amy", 2, 60) for i in range(3)] == [0, 0, 60];
}

test "scopes and actors are counted apart" {
    l = opened();
    assert l.consume("a", "amy", 1, 60) == 0;
    assert l.consume("a", "bo", 1, 60) == 0;
    assert l.consume("b", "amy", 1, 60) == 0;
    assert l.consume("a", "amy", 1, 60) > 0;
}

test "two plugins on one file share one count" {
    first = opened();
    second = opened();
    assert first.consume("login", "amy", 3, 60) == 0;
    assert second.consume("login", "amy", 3, 60) == 0;
    assert first.consume("login", "amy", 3, 60) == 0;
    assert second.consume("login", "amy", 3, 60) == 60;
    assert first.consume("login", "amy", 3, 60) == 60;
}

test "plugins on different files count apart" {
    first = opened("one.db");
    second = opened("two.db");
    assert first.consume("s", "amy", 1, 60) == 0;
    assert second.consume("s", "amy", 1, 60) == 0;
}

test "a use is let go when its window has passed" {
    l = opened();
    assert l.consume("s", "amy", 1, 1) == 0;
    assert l.consume("s", "amy", 1, 1) == 1;
    time.sleep(1.1);
    assert l.consume("s", "amy", 1, 1) == 0;
}

test "a refused use is not counted" {
    l = opened();
    assert l.consume("s", "amy", 1, 2) == 0;
    for i in range(5) {
        assert l.consume("s", "amy", 1, 2) > 0;
    }
    assert l.held() == 1;
}

test "a limit of nothing refuses every use" {
    l = opened();
    assert l.consume("s", "amy", 0, 30) == 30;
}

test "uses past their window are swept" {
    l = SharedLimits(sweep_every=3);
    l.open(ScratchHost());
    l.consume("a", "amy", 5, 1);
    l.consume("b", "amy", 5, 1);
    assert l.held() == 2;
    time.sleep(1.1);
    l.consume("c", "amy", 5, 60);
    assert l.held() == 1;
}

test "many connections counting at once let exactly the limit through" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "race.db");
    results: list[list[int]] = [[], [], [], []];
    workers = [
        threading.Thread(target=lambda { count_into(path, 25, results[i]); })
        for i in range(4)
    ];
    for w in workers {
        w.start();
    }
    for w in workers {
        w.join();
    }
    waits = results[0] + results[1] + results[2] + results[3];
    assert len(waits) == 100;
    assert len([w for w in waits if w == 0]) == 50;
}
