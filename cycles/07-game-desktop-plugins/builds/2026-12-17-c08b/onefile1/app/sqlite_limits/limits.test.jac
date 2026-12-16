import os;
import time;
import from common.contract { Secret }

obj TestHost(Host) {
    def data_dir -> str {
        return os.environ["NEOJAC_TEST_DIR"];
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

def opened(path: str = "", sweep_every: int = 1000) -> SqliteLimits {
    l = SqliteLimits(path=path, sweep_every=sweep_every);
    l.open(TestHost());
    return l;
}

test "the file is shared.db in the data directory unless path says" {
    d = os.environ["NEOJAC_TEST_DIR"];
    assert opened().kept_as() == os.path.join(d, "shared.db");
    assert opened("counts/l.db").kept_as() == os.path.join(d, "counts", "l.db");
    assert os.path.exists(os.path.join(d, "counts", "l.db"));
}

test "a third call in one window waits for the first to pass" {
    l = opened();
    got = [l.consume("try", "amy", 2, 60) for i in range(3)];
    assert got[0] == 0 and got[1] == 0;
    assert got[2] >= 59 and got[2] <= 61;
}

test "scopes and actors count apart" {
    l = opened();
    assert l.consume("try", "amy", 1, 60) == 0;
    assert l.consume("try", "bob", 1, 60) == 0;
    assert l.consume("mail", "amy", 1, 60) == 0;
    assert l.consume("try", "amy", 1, 60) > 0;
}

test "a call is allowed again once its window has passed" {
    l = opened();
    assert l.consume("try", "amy", 1, 1) == 0;
    assert l.consume("try", "amy", 1, 1) > 0;
    time.sleep(1.1);
    assert l.consume("try", "amy", 1, 1) == 0;
}

test "a limit of nothing always waits" {
    assert opened().consume("try", "amy", 0, 30) == 30;
}

test "two plugins on one file share one count" {
    a = opened();
    b = opened();
    assert a.consume("try", "amy", 3, 60) == 0;
    assert b.consume("try", "amy", 3, 60) == 0;
    assert a.consume("try", "amy", 3, 60) == 0;
    assert b.consume("try", "amy", 3, 60) > 0;
    assert a.consume("try", "amy", 3, 60) > 0;
}

test "uses whose window has passed are swept" {
    l = opened(sweep_every=3);
    l.consume("old", "amy", 5, 1);
    l.consume("old", "bob", 5, 1);
    assert l.held() == 2;
    time.sleep(1.1);
    l.consume("new", "amy", 5, 60);
    assert l.held() == 1;
}

test "processes counting one actor at once share one count" {
    p = os.path.join(os.environ["NEOJAC_TEST_DIR"], "shared.db");
    kids: list[int] = [];
    for i in range(4) {
        pid = os.fork();
        if pid == 0 {
            l = opened();
            allowed = 0;
            for j in range(20) {
                if l.consume("upload", "amy", 30, 600) == 0 {
                    allowed += 1;
                }
            }
            os._exit(allowed);
        }
        kids.append(pid);
    }
    total = 0;
    for pid in kids {
        (got, status) = os.waitpid(pid, 0);
        total += os.waitstatus_to_exitcode(status);
    }
    assert total == 30;
    assert opened().consume("upload", "amy", 30, 600) > 0;
    assert os.path.exists(p);
}
