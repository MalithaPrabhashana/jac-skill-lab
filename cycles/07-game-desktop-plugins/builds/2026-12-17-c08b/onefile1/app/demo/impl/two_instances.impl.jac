impl Instance.url(path: str) -> str {
    return f"http://127.0.0.1:{self.port}{path}";
}

impl Checks.expect(what: str, ok: bool, detail: str = "") {
    print(
        ("  ok    " if ok else "  FAIL  ") + what + ("" if ok or detail == "" else f": {detail}")
    );
    if not ok {
        self.failed.append(f"{self.title}: {what}");
    }
}

impl call(
    method: str, url: str, body: bytes | None = None, ctype: str = "application/json"
) -> Reply {
    req = urllib.request.Request(url, data=body, method=method);
    if body is not None {
        req.add_header("Content-Type", ctype);
    }
    try {
        with urllib.request.urlopen(req, timeout=30) as resp {
            return Reply(status=resp.status, body=resp.read());
        }
    } except urllib.error.HTTPError as e {
        return Reply(status=e.code, body=e.read());
    }
}

impl data_of(r: Reply) -> any {
    got = json.loads(r.body);
    if r.status >= 300 or not got.get("ok", False) {
        raise RuntimeError(f"{r.status}: {r.body.decode(errors='replace')}");
    }
    return got["data"];
}

impl project_home -> str {
    for d in [os.getcwd(), os.path.join(os.getcwd(), "demo")] {
        if os.path.exists(os.path.join(d, "archwire.jac"))
            and os.path.exists(os.path.join(d, "service.jac"))
        {
            return d;
        }
    }
    raise RuntimeError("run the check from the demo project, or from the directory above it");
}

impl built(home: str) -> str {
    out = os.path.join(home, ".jac", "two_instances", "api");
    os.makedirs(os.path.dirname(out), exist_ok=True);
    with open(out + ".lock", "w") as lock {
        fcntl.flock(lock.fileno(), fcntl.LOCK_EX);
        done = subprocess.run(
            [os.environ.get("NEOJAC", "neojac"), "build", "api", "-o", out],
            cwd=home,
            capture_output=True,
            text=True,
        );
        fcntl.flock(lock.fileno(), fcntl.LOCK_UN);
    }
    if done.returncode != 0 {
        raise RuntimeError(f"neojac build api failed:\n{done.stdout}{done.stderr}");
    }
    return out;
}

impl start(server: str, name: str, port: int, work: str, env: dict[str, str]) -> Instance {
    data = os.path.join(work, name);
    os.makedirs(data, exist_ok=True);
    given: dict[str, str] = dict(os.environ);
    for k in list(given.keys()) {
        if k.startswith("JAC_") {
            del given[k];
        }
    }
    given["JAC_API_LISTEN"] = f"127.0.0.1:{port}";
    given["JAC_API_DATA"] = data;
    for (k, v) in env.items() {
        given[k] = v;
    }
    log = os.path.join(work, name + ".log");
    with open(log, "w") as out {
        proc = subprocess.Popen([server], env=given, stdout=out, stderr=subprocess.STDOUT);
    }
    i = Instance(name=name, port=port, proc=proc, log=log);
    until = time.time() + 60;
    while time.time() < until {
        if proc.poll() is not None {
            with open(log) as f {
                raise RuntimeError(f"instance {name} ended as it started:\n{f.read()}");
            }
        }
        try {
            if call("GET", i.url("/instance")).status == 200 {
                return i;
            }
        } except OSError {}
        time.sleep(0.2);
    }
    stop(i);
    raise RuntimeError(f"instance {name} did not listen on port {port}");
}

impl stop(i: Instance) {
    if i.proc.poll() is None {
        i.proc.terminate();
        try {
            i.proc.wait(timeout=10);
        } except subprocess.TimeoutExpired {
            i.proc.kill();
            i.proc.wait();
        }
    }
}

impl ping(i: Instance) -> int {
    return call("GET", i.url("/ping")).status;
}

impl begin_file(i: Instance, size: int, ctype: str) -> tuple[str, int] {
    d = data_of(
        call(
            "POST",
            i.url("/__jac/files?for=" + FOR),
            json.dumps({"size": size, "ctype": ctype}).encode(),
        ),
    );
    return (str(d["id"]), int(d["piece"]));
}

impl send_piece(i: Instance, id: str, offset: int, piece: bytes) -> int {
    d = data_of(
        call(
            "POST",
            i.url(f"/__jac/files/{id}?for={FOR}&at={offset}"),
            piece,
            "application/octet-stream",
        ),
    );
    return int(d["size"]);
}

impl finish_file(i: Instance, id: str) -> dict[str, any] {
    d: dict[str, any] = data_of(call("POST", i.url(f"/__jac/files/{id}/done?for={FOR}")));
    return d;
}

impl keep(i: Instance, doc: dict[str, any]) -> Reply {
    return call(
        "POST", i.url("/__jac/call/api/service/upload"), json.dumps({"args": {"doc": doc}}).encode()
    );
}

impl fetch(i: Instance, id: str) -> Reply {
    return call("GET", i.url(f"/__jac/files/{id}"));
}

impl download(i: Instance, doc: dict[str, any]) -> Reply {
    r = call("GET", i.url("/download?doc=" + quote(json.dumps(doc))));
    if r.status != 200 {
        return r;
    }
    return Reply(status=200, body=base64.b64decode(str(data_of(r))));
}

impl sample(n: int, seed: int) -> bytes {
    return bytes([(j * 31 + seed) % 256 for j in range(n)]);
}

impl check_shared(server: str, work: str, ports: tuple[int, int] = (9981, 9982)) -> Checks {
    c = Checks(title="sqlite_limits and sqlite_files");
    print(f"two instances with {c.title}, one SQLite file between them:");
    work = os.path.join(work, "shared");
    db = os.path.join(work, "shared.db");
    env = {"JAC_LIMITS_PATH": db, "JAC_FILES_PATH": db};
    a = start(server, "a", ports[0], work, env);
    try {
        b = start(server, "b", ports[1], work, env);
        try {
            pa = data_of(call("GET", a.url("/instance")));
            pb = data_of(call("GET", b.url("/instance")));
            c.expect("the two instances are two processes", pa != pb, f"{pa} and {pb}");
            got = [ping(a), ping(a), ping(b), ping(b), ping(a)];
            c.expect(
                "a limit of 3 a minute lets 3 calls through across both, then refuses on each",
                got == [200, 200, 200, 429, 429],
                str(got),
            );
            whole = sample(200000, 7);
            (id, piece) = begin_file(a, len(whole), "application/octet-stream");
            c.expect("a piece is the size jac.toml gives", piece == 65536, str(piece));
            at = 0;
            while at < len(whole) {
                at = send_piece(a, id, at, whole[at:at + piece]);
            }
            doc = finish_file(a, id);
            c.expect(
                "a file uploaded in pieces to a is kept whole", int(doc["size"]) == len(whole)
            );
            c.expect("a's upload endpoint takes it", keep(a, doc).status == 200);
            r = fetch(b, id);
            c.expect(
                "b serves the bytes a was sent", r.status == 200 and r.body == whole, str(r.status)
            );
            r = download(b, doc);
            c.expect(
                "b's download endpoint gives them too",
                r.status == 200 and r.body == whole,
                str(r.status),
            );
            half = sample(150000, 11);
            (id2, piece2) = begin_file(a, len(half), "application/octet-stream");
            send_piece(a, id2, 0, half[0:piece2]);
            c.expect("b does not serve a file a has only begun", fetch(b, id2).status == 404);
            c.expect(
                "a does not serve it either while it is not whole", fetch(a, id2).status == 404
            );
            at = piece2;
            while at < len(half) {
                at = send_piece(b, id2, at, half[at:at + piece2]);
            }
            doc2 = finish_file(b, id2);
            r = fetch(a, id2);
            c.expect(
                "a file begun at a and finished at b is read whole at a",
                r.status == 200 and r.body == half,
                str(r.status),
            );
            c.expect("b's upload endpoint takes it", keep(b, doc2).status == 200);
            c.expect(
                "nothing was kept in either instance's data directory",
                not os.path.exists(os.path.join(work, "a", "shared.db"))
                    and not os.path.exists(os.path.join(work, "b", "shared.db")),
            );
        } finally {
            stop(b);
        }
    } finally {
        stop(a);
    }
    return c;
}

impl check_standard(server: str, work: str, ports: tuple[int, int] = (9983, 9984)) -> Checks {
    c = Checks(title="memory_limits and local_files");
    print(f"two instances with neojac's standard {c.title}, for comparison:");
    work = os.path.join(work, "standard");
    env = {"JAC_LIMITS": "memory_limits", "JAC_FILES": "local_files"};
    a = start(server, "a", ports[0], work, env);
    try {
        b = start(server, "b", ports[1], work, env);
        try {
            got = [ping(a), ping(a), ping(a), ping(b), ping(b), ping(b), ping(a)];
            c.expect(
                "each counts apart: 3 calls through on each",
                got == [200, 200, 200, 200, 200, 200, 429],
                str(got),
            );
            whole = sample(1000, 3);
            (id, piece) = begin_file(a, len(whole), "application/octet-stream");
            send_piece(a, id, 0, whole);
            finish_file(a, id);
            c.expect("a serves its own upload", fetch(a, id).body == whole);
            c.expect("b has no file a was sent", fetch(b, id).status == 404);
        } finally {
            stop(b);
        }
    } finally {
        stop(a);
    }
    return c;
}
