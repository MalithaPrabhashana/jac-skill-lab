impl Reply.data -> any {
    return json.loads(self.body.decode("utf-8")).get("data");
}

impl Instance.base -> str {
    return f"http://127.0.0.1:{self.port}";
}

impl expect(what: str, holds: bool) {
    print(("ok    " if holds else "FAIL  ") + what);
    if not holds {
        failed.append(what);
    }
}

impl request(url: str, data: bytes | None, ctype: str = "application/json") -> Reply {
    req = urllib.request.Request(
        url, data=data, headers={"Content-Type": ctype}, method="GET" if data is None else "POST"
    );
    try {
        with urllib.request.urlopen(req, timeout=30) as resp {
            return Reply(status=resp.status, body=resp.read());
        }
    } except urllib.error.HTTPError as e {
        return Reply(status=e.code, body=e.read());
    }
}

impl call(at: Instance, name: str, args: dict[str, any]) -> Reply {
    body = json.dumps({"args": args}).encode("utf-8") if args else b"";
    return request(f"{at.base()}/__jac/call/api/server/{name}", body);
}

impl started(name: str, program: str, port: int, data_dir: str, env: dict[str, str]) -> Instance {
    log = data_dir + ".log";
    whole: dict[str, str] = dict(os.environ);
    whole.update(env);
    whole["JAC_DEMO_LISTEN"] = f"127.0.0.1:{port}";
    whole["JAC_DEMO_DATA"] = data_dir;
    out = open(log, "w");
    proc = subprocess.Popen([program], env=whole, stdout=out, stderr=subprocess.STDOUT);
    out.close();
    deadline = time.time() + 30;
    while time.time() < deadline {
        with open(log) as f {
            if "listening on" in f.read() {
                return Instance(name=name, port=port, proc=proc, log=log);
            }
        }
        if proc.poll() is not None {
            break;
        }
        time.sleep(0.1);
    }
    proc.terminate();
    with open(log) as f {
        print(f.read());
    }
    raise RuntimeError(f"instance {name} did not start on port {port}");
}

impl stop(them: list[Instance]) {
    for i in them {
        i.proc.terminate();
    }
    for i in them {
        i.proc.wait(timeout=10);
    }
}

impl begun(at: Instance, size: int) -> tuple[str, int] {
    r = request(
        f"{at.base()}/__jac/files?for=api/server/upload",
        json.dumps({"size": size, "ctype": "text/plain"}).encode("utf-8"),
    );
    d = r.data();
    return (str(d["id"]), int(d["piece"]));
}

impl put_piece(at: Instance, id: str, offset: int, piece: bytes) -> Reply {
    return request(
        f"{at.base()}/__jac/files/{id}?for=api/server/upload&at={offset}",
        piece,
        "application/octet-stream",
    );
}

impl send(over: list[Instance], text: bytes) -> tuple[dict[str, any], int] {
    (id, piece) = begun(over[0], len(text));
    offset = 0;
    pieces = 0;
    while offset < len(text) {
        r = put_piece(over[pieces % len(over)], id, offset, text[offset:offset + piece]);
        offset = int(r.data()["size"]);
        pieces += 1;
    }
    done = request(
        f"{over[pieces % len(over)].base()}/__jac/files/{id}/done?for=api/server/upload", b""
    );
    return (done.data(), pieces);
}

impl shared_run(program: str, top: str, ports: list[int]) {
    print("-- two instances, each with its own data directory, both plugins on one SQLite file");
    shared = os.path.join(top, "shared.db");
    env = {"JAC_LIMITS_PATH": shared, "JAC_FILES_PATH": shared};
    a = started("a", program, ports[0], os.path.join(top, "shared-a"), env);
    b = started("b", program, ports[1], os.path.join(top, "shared-b"), env);
    try {
        pings = [call(a, "ping", {}), call(b, "ping", {}), call(a, "ping", {})];
        expect(
            "three pings, spread over both instances, are let through",
            [p.status for p in pings] == [200, 200, 200],
        );
        expect("the two instances are two processes", pings[0].data() != pings[1].data());
        expect("the fourth ping, at b, is refused: 429", call(b, "ping", {}).status == 429);
        expect("so is a fifth, at a: 429", call(a, "ping", {}).status == 429);

        text = ("a line of the shared upload\n" * 8000).encode("utf-8");
        (file, pieces) = send([a, b], text);
        expect(
            f"a file sent in {pieces} pieces, to a and b in turn, is whole",
            pieces > 2 and int(file["size"]) == len(text),
        );
        kept = call(a, "upload", {"file": file, "name": "lines.txt"});
        expect("a keeps it with its upload endpoint", kept.status == 200);
        got = call(b, "download", {"file": file});
        expect(
            "b's download endpoint gives back every byte",
            got.status == 200 and got.data() == text.decode("utf-8"),
        );
        raw = request(f"{b.base()}/__jac/files/{file['id']}", None);
        expect("b serves it at /__jac/files/<id>", raw.status == 200 and raw.body == text);

        (half, piece) = begun(a, len(text));
        put_piece(a, half, 0, text[:piece]);
        expect(
            "a file begun at a and not finished is no whole file at b",
            request(f"{b.base()}/__jac/files/{half}", None).status == 404,
        );
        unfinished = {"id": half, "size": piece, "ctype": "text/plain"};
        expect(
            "nor can b's download endpoint be given it",
            call(b, "download", {"file": unfinished}).status != 200,
        );
    } finally {
        stop([a, b]);
    }
}

impl standard_run(program: str, top: str, ports: list[int]) {
    print("-- the same, with neojac's standard plugins, which keep both per instance");
    env = {"JAC_LIMITS": "memory_limits", "JAC_FILES": "local_files"};
    a = started("a", program, ports[0], os.path.join(top, "standard-a"), env);
    b = started("b", program, ports[1], os.path.join(top, "standard-b"), env);
    try {
        pings = [call(a, "ping", {}).status for i in range(3)] + [
            call(b, "ping", {}).status
            for i in range(3)
        ];
        expect("each instance lets three pings through: six in all", pings == [200] * 6);
        (file, pieces) = send([a], b"kept at a alone\n");
        expect("a file sent to a", int(file["size"]) == 16);
        expect(
            "is not found at b", request(f"{b.base()}/__jac/files/{file['id']}", None).status == 404
        );
    } finally {
        stop([a, b]);
    }
}
