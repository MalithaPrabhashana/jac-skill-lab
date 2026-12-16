import os;
import sqlite3;
import subprocess;
import sys;
import time;
import from common.contract { Host, Secret }

obj TestHost(Host) {
    def data_dir -> str {
        return os.environ["NEOJAC_TEST_DIR"];
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

def opened(path: str = "", sweep_every: int = 1024) -> SharedLimits {
    l = SharedLimits(path=path, sweep_every=sweep_every);
    l.open(TestHost());
    return l;
}

def in_dir(name: str) -> str {
    return os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
}

test "a third call in one window waits, as memory_limits says" {
    l = opened();
    assert [l.consume("try", "amy", 2, 60) for i in range(3)] == [0, 0, 60];
}

test "the default file is sqlshare.db in the data directory" {
    l = opened();
    l.consume("try", "amy", 1, 60);
    assert os.path.exists(in_dir("sqlshare.db"));
}

test "a path setting puts the file where it says" {
    p = in_dir("elsewhere/limits.db");
    l = opened(path=p);
    l.consume("try", "amy", 1, 60);
    assert os.path.exists(p);
    assert not os.path.exists(in_dir("sqlshare.db"));
}

test "actors and scopes are counted apart" {
    l = opened();
    assert l.consume("try", "amy", 1, 60) == 0;
    assert l.consume("try", "bo", 1, 60) == 0;
    assert l.consume("post", "amy", 1, 60) == 0;
    assert l.consume("try", "amy", 1, 60) > 0;
}

test "a use is let go once its window has passed" {
    l = opened();
    assert l.consume("try", "amy", 1, 1) == 0;
    assert l.consume("try", "amy", 1, 1) == 1;
    time.sleep(1.1);
    assert l.consume("try", "amy", 1, 1) == 0;
}

test "a limit of nothing always waits its window" {
    l = opened();
    assert l.consume("try", "amy", 0, 30) == 30;
}

test "two plugins on one file share one count" {
    a = opened();
    b = opened();
    assert a.consume("try", "amy", 3, 60) == 0;
    assert b.consume("try", "amy", 3, 60) == 0;
    assert a.consume("try", "amy", 3, 60) == 0;
    assert b.consume("try", "amy", 3, 60) == 60;
    assert a.consume("try", "amy", 3, 60) == 60;
}

test "the counts outlast the plugin that made them" {
    a = opened();
    a.consume("try", "amy", 1, 60);
    b = opened();
    assert b.consume("try", "amy", 1, 60) == 60;
}

test "worker: counts ten uses in the file LIMITS_WORKER_DB names" {
    p = os.environ.get("LIMITS_WORKER_DB", "");
    if p != "" {
        l = SharedLimits(path=p, busy_ms=60000);
        l.open(TestHost());
        allowed = 0;
        for j in range(10) {
            if l.consume("try", "amy", 23, 600) == 0 {
                allowed += 1;
            }
        }
        with open(f"{p}.{os.getpid()}.allowed", "w") as f {
            f.write(str(allowed));
        }
    }
}

test "processes counting one actor at once allow the limit exactly" {
    p = in_dir("shared.db");
    opened(path=p);
    env: dict[str, str] = dict(os.environ);
    env["LIMITS_WORKER_DB"] = p;
    started = [
        subprocess.Popen(
            [sys.argv[0], "--test", "worker: counts ten uses in the file LIMITS_WORKER_DB names"],
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        for i in range(5)
    ];
    for w in started {
        (out, err) = w.communicate();
        assert w.returncode == 0, f"a worker failed: {out}";
    }
    counts: list[int] = [];
    for name in os.listdir(os.environ["NEOJAC_TEST_DIR"]) {
        if name.endswith(".allowed") {
            with open(in_dir(name)) as f {
                counts.append(int(f.read()));
            }
        }
    }
    assert len(counts) == 5 and sum(counts) == 23, str(counts);
}

test "a sweep lets go of every use whose window has passed" {
    l = opened(sweep_every=3);
    l.consume("a", "amy", 5, 1);
    l.consume("b", "amy", 5, 1);
    l.consume("c", "amy", 5, 600);
    assert l.held() == 3;
    time.sleep(1.1);
    assert l.sweep() == 2;
    assert l.held() == 1;
}

test "every so many calls sweep by themselves" {
    l = opened(sweep_every=3);
    l.consume("a", "amy", 5, 1);
    l.consume("b", "amy", 5, 1);
    time.sleep(1.1);
    l.consume("c", "amy", 5, 600);
    assert l.held() == 1;
}

test "a setting out of range is refused as it opens" {
    l = SharedLimits(sweep_every=0);
    try {
        l.open(TestHost());
        assert False, "opened";
    } except ValueError {}
}

test "the plugin keeps its tables as a part of the shared file" {
    opened();
    db = sqlite3.connect(in_dir("sqlshare.db"));
    parts = [
        (str(r[0]), int(r[1]))
        for r in db.execute("select part, version from sqlshare_parts")
    ];
    db.close();
    assert parts == [("shared_limits", 1)];
}
