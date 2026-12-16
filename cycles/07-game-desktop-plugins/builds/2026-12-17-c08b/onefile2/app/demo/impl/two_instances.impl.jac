impl Reply.data -> any {
    return json.loads(self.body.decode("utf-8")).get("data");
}

impl Instance.base -> str {
    return f"http://127.0.0.1:{self.port}";
}

impl Instance.start(exe: str, shared_db: str) {
    env: dict[str, str] = dict(os.environ);
    env["JAC_API_LISTEN"] = f"127.0.0.1:{self.port}";
    env["JAC_API_DATA"] = self.data_dir;
    if env.get("JAC_LIMITS", "shared_limits") == "shared_limits" {
        env["JAC_LIMITS_PATH"] = shared_db;
    }
    if env.get("JAC_FILES", "shared_files") == "shared_files" {
        env["JAC_FILES_PATH"] = shared_db;
    }
    out = open(self.log, "w");
    self.proc = subprocess.Popen([exe], env=env, stdout=out, stderr=subprocess.STDOUT);
    out.close();
}

impl Instance.wait_ready(seconds: float) {
    deadline = time.monotonic() + seconds;
    while time.monotonic() < deadline {
        if self.proc.poll() is not None {
            break;
        }
        with open(self.log) as f {
            if "listening on" in f.read() {
                return;
            }
        }
        time.sleep(0.1);
    }
    with open(self.log) as f {
        said = f.read();
    }
    raise RuntimeError(f"instance {self.name} did not start:\n{said}");
}

impl Instance.stop {
    if self.proc is not None and self.proc.poll() is None {
        self.proc.terminate();
        try {
            self.proc.wait(timeout=10);
        } except subprocess.TimeoutExpired {
            self.proc.kill();
            self.proc.wait();
        }
    }
}

impl Instance.get(path: str) -> Reply {
    try {
        with urllib.request.urlopen(self.base() + path, timeout=30) as r {
            return Reply(status=int(r.status), body=r.read());
        }
    } except urllib.error.HTTPError as e {
        return Reply(status=int(e.code), body=e.read());
    }
}

impl Instance.post(path: str, body: bytes, ctype: str = "application/json") -> Reply {
    req = urllib.request.Request(
        self.base() + path, data=body, headers={"Content-Type": ctype}, method="POST"
    );
    try {
        with urllib.request.urlopen(req, timeout=30) as r {
            return Reply(status=int(r.status), body=r.read());
        }
    } except urllib.error.HTTPError as e {
        return Reply(status=int(e.code), body=e.read());
    }
}

impl Instance.call(name: str, args: dict[str, any]) -> Reply {
    return self.post(f"/__jac/call/api/svc/{name}", json.dumps({"args": args}).encode("utf-8"));
}

impl expect(what: str, ok: bool, detail: str = "") {
    print(("ok    " if ok else "FAIL  ") + what + ("" if ok or detail == "" else f": {detail}"));
    if not ok {
        failures.append(what);
    }
}

impl api_executable(project_dir: str) -> str {
    if len(sys.argv) > 1 {
        return os.path.abspath(sys.argv[1]);
    }
    exe = os.path.join(project_dir, ".jac", "two_instances", "api");
    os.makedirs(os.path.dirname(exe), exist_ok=True);
    print("building the api app ...");
    subprocess.run(["neojac", "build", "api", "-o", exe], cwd=project_dir, check=True);
    return exe;
}

impl check_limits(a: Instance, b: Instance) {
    order = [a, b, a, b, a];
    got = [i.call("hello", {"name": i.name}).status for i in order];
    print("hello, called on", " ".join([i.name for i in order]), "->", got);
    expect(
        "the first 3 calls, spread over both instances, are allowed",
        got[0:3] == [200, 200, 200],
        str(got),
    );
    expect(
        "the 4th and 5th calls are refused by whichever instance gets them",
        got[3:5] == [429, 429],
        str(got),
    );
}

impl send_file(
    begin_at: Instance, others: list[Instance], data: bytes, finish: bool
) -> dict[str, any] {
    began = begin_at.post(
        f"/__jac/files?for={UPLOAD}",
        json.dumps({"size": len(data), "ctype": "text/plain"}).encode("utf-8"),
    );
    if began.status != 200 {
        raise RuntimeError(f"begin: {began.status} {began.body}");
    }
    id = str(began.data()["id"]);
    piece = int(began.data()["piece"]);
    senders = [begin_at] + others;
    at = 0;
    n = 0;
    while at < len(data) {
        if not finish and at + piece >= len(data) {
            break;
        }
        to = senders[n % len(senders)];
        r = to.post(
            f"/__jac/files/{id}?for={UPLOAD}&at={at}",
            data[at:at + piece],
            "application/octet-stream",
        );
        if r.status != 200 {
            raise RuntimeError(f"piece at {at} to {to.name}: {r.status} {r.body}");
        }
        at = int(r.data()["size"]);
        n += 1;
    }
    print(
        f"file {id[0:12]}...: {n} pieces of {piece} bytes, sent to",
        " ".join([senders[i % len(senders)].name for i in range(n)]),
    );
    if not finish {
        return {"id": id, "size": len(data), "ctype": "text/plain"};
    }
    done = senders[n % len(senders)].post(f"/__jac/files/{id}/done?for={UPLOAD}", b"");
    if done.status != 200 {
        raise RuntimeError(f"done: {done.status} {done.body}");
    }
    return done.data();
}

impl check_files(a: Instance, b: Instance) {
    data = ("".join([f"line {i} of a file sent to two instances\n" for i in range(5000)])).encode(
        "utf-8"
    );
    f = send_file(a, [b], data, True);
    kept = a.call("upload", {"doc": f});
    expect(
        "instance A takes the file whose pieces went to A and B",
        kept.status == 200,
        str(kept.body[0:200]),
    );
    id = str(f["id"]);
    for i in [b, a] {
        r = i.get(f"/__jac/files/{id}");
        expect(
            f"instance {i.name} serves the file's {len(data)} bytes whole",
            r.status == 200 and r.body == data,
            f"{r.status}, {len(r.body)} bytes",
        );
    }
    d = b.call("download", {"doc": f});
    expect(
        "instance B's download endpoint reads the file",
        d.status == 200 and d.data() == data.decode("utf-8"),
        f"{d.status} {d.body[0:200]}",
    );
    half = send_file(b, [], data, False);
    hid = str(half["id"]);
    for i in [a, b] {
        r = i.get(f"/__jac/files/{hid}");
        expect(
            f"instance {i.name} does not serve a file begun and not finished",
            r.status == 404,
            str(r.status),
        );
    }
    r = a.call("download", {"doc": half});
    expect(
        "instance A's download endpoint refuses the unfinished file", r.status != 200, str(r.status)
    );
    for i in [a, b] {
        expect(
            f"instance {i.name} kept no files of its own in its data directory",
            not os.path.exists(os.path.join(i.data_dir, "files")),
        );
    }
}

impl main -> int {
    project_dir = os.getcwd();
    exe = api_executable(project_dir);
    work = os.path.join(project_dir, ".jac", "two_instances", f"run-{os.getpid()}");
    os.makedirs(work);
    shared_db = os.path.join(work, "shared", "sqlshare.db");
    a = Instance(
        name="A", port=PORTS[0], data_dir=os.path.join(work, "a"), log=os.path.join(work, "a.log")
    );
    b = Instance(
        name="B", port=PORTS[1], data_dir=os.path.join(work, "b"), log=os.path.join(work, "b.log")
    );
    try {
        for i in [a, b] {
            i.start(exe, shared_db);
        }
        for i in [a, b] {
            i.wait_ready(60.0);
        }
        print(
            f"A on {a.base()}, B on {b.base()}, each with a data directory of its own under {work}"
        );
        print(
            "limits:",
            os.environ.get("JAC_LIMITS", "shared_limits"),
            "  files:",
            os.environ.get("JAC_FILES", "shared_files"),
            "  the shared plugins' file:",
            shared_db,
        );
        check_limits(a, b);
        check_files(a, b);
    } except Exception as e {
        expect("the check ran to its end", False, f"{type(e).__name__}: {e}");
    } finally {
        for i in [a, b] {
            i.stop();
        }
    }
    if len(failures) > 0 {
        print(f"{len(failures)} checks failed; the instances' output is in {work}");
        return 1;
    }
    shutil.rmtree(work);
    print("every check passed: the two instances share their limits and their files");
    return 0;
}
