impl Instance.url(path: str) -> str {
    return f"http://127.0.0.1:{self.port}{path}";
}

impl expect(what: str, ok: bool, got: any) {
    print(("ok    " if ok else "FAIL  ") + what + ("" if ok else f": got {got}"), flush=True);
    if not ok {
        FAILURES.append(what);
    }
}

impl request(url: str, body: bytes | None, ctype: str) -> tuple[int, bytes] {
    req = urllib.request.Request(url, data=body, method="GET" if body is None else "POST");
    if body is not None {
        req.add_header("Content-Type", ctype);
    }
    try {
        with urllib.request.urlopen(req, timeout=30) as resp {
            return (resp.status, resp.read());
        }
    } except urllib.error.HTTPError as e {
        return (e.code, e.read());
    }
}

impl call(inst: Instance, path: str, payload: any) -> tuple[int, any] {
    (status, body) = request(
        inst.url(path), json.dumps(payload).encode("utf-8"), "application/json"
    );
    return (status, json.loads(body.decode("utf-8")));
}

impl ping(inst: Instance) -> int {
    (status, body) = request(inst.url("/__jac/call/demo/service/ping"), b"", "application/json");
    return status;
}

impl begin(inst: Instance, size: int, ctype: str) -> tuple[str, int] {
    (status, reply) = call(
        inst, "/__jac/files?for=demo/service/upload", {"size": size, "ctype": ctype}
    );
    if status != 200 {
        raise RuntimeError(f"begin on {inst.name}: {status} {reply}");
    }
    return (reply["data"]["id"], reply["data"]["piece"]);
}

impl put_piece(inst: Instance, id: str, at: int, piece: bytes) -> int {
    (status, body) = request(
        inst.url(f"/__jac/files/{id}?for=demo/service/upload&at={at}"),
        piece,
        "application/octet-stream",
    );
    reply = json.loads(body.decode("utf-8"));
    if status != 200 {
        raise RuntimeError(f"piece at {at} on {inst.name}: {status} {reply}");
    }
    return reply["data"]["size"];
}

impl done(inst: Instance, id: str) -> any {
    (status, reply) = call(inst, f"/__jac/files/{id}/done?for=demo/service/upload", {});
    if status != 200 {
        raise RuntimeError(f"done on {inst.name}: {status} {reply}");
    }
    return reply["data"];
}

impl raw(inst: Instance, id: str) -> tuple[int, bytes] {
    return request(inst.url(f"/__jac/files/{id}"), None, "");
}

impl sample(size: int) -> bytes {
    return bytes([(i * 7 + i // 256) % 256 for i in range(size)]);
}

impl start(inst: Instance, binary: str, data_dir: str, extra: dict[str, str], log: str) {
    env = os.environ.copy();
    for key in list(env.keys()) {
        if key.startswith("JAC_LIMITS") or key.startswith("JAC_FILES") {
            del env[key];
        }
    }
    env["JAC_DEMO_LISTEN"] = f"127.0.0.1:{inst.port}";
    env["JAC_DEMO_DATA"] = data_dir;
    for (k, v) in extra.items() {
        env[k] = v;
    }
    out = open(log, "w");
    inst.proc = subprocess.Popen([binary], env=env, stdout=out, stderr=subprocess.STDOUT);
    give_up = time.monotonic() + 30.0;
    while time.monotonic() < give_up {
        with open(log) as f {
            if "listening on" in f.read() {
                return;
            }
        }
        if inst.proc.poll() is not None {
            break;
        }
        time.sleep(0.1);
    }
    with open(log) as f {
        raise RuntimeError(f"{inst.name} did not start: {f.read()}");
    }
}

impl stop(inst: Instance) {
    p = inst.proc;
    if p is not None and p.poll() is None {
        p.terminate();
        p.wait(timeout=10);
    }
    inst.proc = None;
}

impl run_round(binary: str, work: str, shared: bool) {
    label = "shared" if shared else "control";
    top = os.path.join(work, label);
    shutil.rmtree(top, ignore_errors=True);
    os.makedirs(top);
    shared_db = os.path.join(top, "common", "shared.db");
    extra: dict[str, str] = {};
    if shared {
        extra["JAC_LIMITS_PATH"] = shared_db;
        extra["JAC_FILES_PATH"] = shared_db;
    } else {
        extra["JAC_LIMITS"] = "memory_limits";
        extra["JAC_FILES"] = "local_files";
    }
    a = Instance(name="A", port=PORTS[0]);
    b = Instance(name="B", port=PORTS[1]);
    print(f"--- {label}: two instances at once, data in {top}/a and {top}/b", flush=True);
    try {
        start(a, binary, os.path.join(top, "a"), extra, os.path.join(top, "a.log"));
        start(b, binary, os.path.join(top, "b"), extra, os.path.join(top, "b.log"));
        statuses = [ping(a), ping(b), ping(a), ping(b), ping(a)];
        if shared {
            expect(
                "ping A,B,A,B,A: three in all are admitted, then 429 on both",
                statuses == [200, 200, 200, 429, 429],
                statuses,
            );
        } else {
            expect(
                "control: each instance counts its own, so A,B,A,B are all admitted",
                statuses[0:4] == [200, 200, 200, 200],
                statuses,
            );
        }
        data = sample(200000);
        (id, piece) = begin(a, len(data), "application/octet-stream");
        at = 0;
        while at < len(data) {
            at = put_piece(a, id, at, data[at:at + piece]);
        }
        kept = done(a, id);
        (status, reply) = call(
            a, "/__jac/call/demo/service/upload", {"args": {"data": kept, "name": "sample.bin"}}
        );
        expect(
            f"upload to A in {(len(data) + piece - 1) // piece} pieces of {piece}",
            status == 200 and reply["data"]["id"] == id,
            reply,
        );
        (status, body) = raw(b, id);
        if shared {
            expect(
                "B reads A's upload byte for byte (GET /__jac/files/<id>)",
                status == 200 and body == data,
                status,
            );
            (status, reply) = call(
                b,
                "/__jac/call/demo/service/download",
                {"args": {"data": kept, "name": "sample.bin"}},
            );
            got = base64.b64decode(reply["data"]["content"]) if status == 200 else b"";
            expect(
                "B's download endpoint gives A's upload",
                got == data and reply["data"]["size"] == len(data),
                status,
            );
            more = sample(150000);
            (id2, piece2) = begin(a, len(more), "application/octet-stream");
            put_piece(a, id2, 0, more[0:piece2]);
            (status, body) = raw(b, id2);
            expect(
                "a file begun on A and not finished is not served whole by B", status == 404, status
            );
            at = piece2;
            while at < len(more) {
                at = put_piece(b, id2, at, more[at:at + piece2]);
            }
            done(b, id2);
            (status, body) = raw(a, id2);
            expect(
                "begun on A, finished on B: A reads it whole",
                status == 200 and body == more,
                status,
            );
            expect(
                f"one shared file at {shared_db}",
                os.path.exists(shared_db),
                os.listdir(os.path.dirname(shared_db)),
            );
            in_data = [d for d in ["a", "b"] if os.path.exists(os.path.join(top, d, "shared.db"))];
            expect("no shared.db in either data directory", len(in_data) == 0, in_data);
        } else {
            expect(
                "control: B cannot read A's upload when the files are kept in A's folder",
                status == 404,
                status,
            );
        }
    } except Exception as e {
        expect(f"{label} round ran to the end", False, f"{type(e).__name__}: {e}");
    } finally {
        stop(a);
        stop(b);
    }
}
