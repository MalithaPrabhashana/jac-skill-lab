import os;
import subprocess;
import sys;
import from common.contract { Secret }

obj TestHost(Host) {
    has dir: str;

    def data_dir -> str {
        return self.dir;
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

def test_dir -> str {
    return os.environ["NEOJAC_TEST_DIR"];
}

def opened(path: str = "shared.db", sweep_every: int = 1024) -> SqliteLimits {
    limits = SqliteLimits(path=path, sweep_every=sweep_every);
    limits.open(TestHost(dir=test_dir()));
    return limits;
}

with entry {
    if "SQLITE_LIMITS_WORKER" in os.environ {
        code = 0;
        try {
            mine = opened();
            admitted = 0;
            for j in range(10) {
                if mine.consume("burst", "amy", 25, 60) == 0 {
                    admitted += 1;
                }
            }
            print(admitted, flush=True);
        } except Exception as e {
            print(f"{type(e).__name__}: {e}", flush=True);
            code = 1;
        }
        os._exit(code);
    }
}

test "the third use of two in a minute waits the minute, as memory_limits says" {
    limits = opened();
    assert [limits.consume("try", "amy", 2, 60) for i in range(3)] == [0, 0, 60];
}

test "the default file is shared.db in the data directory" {
    opened().consume("try", "amy", 1, 60);
    assert os.path.exists(os.path.join(test_dir(), "shared.db"));
}

test "a path that is absolute is used as it is" {
    elsewhere = os.path.join(test_dir(), "other", "limits.db");
    opened(path=elsewhere).consume("try", "amy", 1, 60);
    assert os.path.exists(elsewhere);
    assert not os.path.exists(os.path.join(test_dir(), "shared.db"));
}

test "scopes and actors are counted apart" {
    limits = opened();
    assert limits.consume("send", "amy", 1, 60) == 0;
    assert limits.consume("send", "bo", 1, 60) == 0;
    assert limits.consume("read", "amy", 1, 60) == 0;
    assert limits.consume("send", "amy", 1, 60) > 0;
}

test "a refused use is not counted, and a use is admitted again once the oldest has passed" {
    limits = opened();
    assert limits.consume("try", "amy", 1, 1) == 0;
    assert limits.consume("try", "amy", 1, 1) == 1;
    assert limits.standing("try", "amy") == 1;
    time.sleep(1.1);
    assert limits.consume("try", "amy", 1, 1) == 0;
}

test "two plugins opened on one file share one count" {
    first = opened();
    second = opened();
    assert first.consume("try", "amy", 3, 60) == 0;
    assert second.consume("try", "amy", 3, 60) == 0;
    assert first.consume("try", "amy", 3, 60) == 0;
    assert second.consume("try", "amy", 3, 60) == 60;
    assert first.consume("try", "amy", 3, 60) == 60;
}

test "processes counting one actor at once admit the limit and no more" {
    opened().consume("warm", "up", 1, 60);
    env = os.environ.copy();
    env["SQLITE_LIMITS_WORKER"] = "burst";
    started = [
        subprocess.Popen(
            [sys.executable] + sys.argv[1:], env=env, stdout=subprocess.PIPE, text=True
        )
        for i in range(4)
    ];
    total = 0;
    for p in started {
        (out, _) = p.communicate();
        assert p.returncode == 0, f"a worker failed: {out}";
        total += int(out.strip());
    }
    assert total == 25;
    assert opened().standing("burst", "amy") == 25;
}

test "a sweep lets go of every actor whose uses have all passed" {
    limits = opened(sweep_every=1);
    limits.consume("try", "gone", 1, 1);
    time.sleep(1.1);
    limits.consume("try", "amy", 1, 60);
    left = limits.kept().rows("SELECT DISTINCT actor FROM limit_uses");
    assert [r[0] for r in left] == ["amy"];
}
