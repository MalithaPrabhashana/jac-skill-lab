impl expect(ok: bool, what: str) {
    print(("PASS " if ok else "FAIL ") + what);
    if not ok {
        failures.append(what);
    }
}

impl send(req: any) -> tuple[int, any] {
    try {
        with urllib.request.urlopen(req, timeout=20.0) as resp {
            return (resp.status, json.loads(resp.read()));
        }
    } except urllib.error.HTTPError as e {
        return (e.code, json.loads(e.read()));
    }
}

impl call(port: int, name: str, args: dict[str, any]) -> tuple[int, any] {
    req = urllib.request.Request(
        f"http://127.0.0.1:{port}/__jac/call/demo/api/{name}",
        data=json.dumps({"args": args}).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="POST",
    );
    return send(req);
}

impl post_bytes(url: str, body: bytes, ctype: str) -> tuple[int, any] {
    req = urllib.request.Request(url, data=body, headers={"Content-Type": ctype}, method="POST");
    return send(req);
}

impl fetch(url: str) -> tuple[int, bytes] {
    try {
        with urllib.request.urlopen(url, timeout=20.0) as resp {
            return (resp.status, resp.read());
        }
    } except urllib.error.HTTPError as e {
        return (e.code, b"");
    }
}

impl is_up(port: int) -> bool {
    try {
        urllib.request.urlopen(f"http://127.0.0.1:{port}/", timeout=2.0);
        return True;
    } except urllib.error.HTTPError {
        return True;
    } except urllib.error.URLError {
        return False;
    }
}

impl upload_file(port: int, name: str, payload: bytes) -> str {
    size = len(payload);
    begun = post_bytes(
        f"http://127.0.0.1:{port}/__jac/files?for=demo/api/upload",
        json.dumps({"size": size, "ctype": "text/plain"}).encode("utf-8"),
        "application/json",
    );
    fid: str = begun[1]["data"]["id"];
    piece: int = begun[1]["data"]["piece"];
    expect(begun[0] == 200 and size <= piece, "a file is begun at instance A");
    sent = post_bytes(
        f"http://127.0.0.1:{port}/__jac/files/{fid}?for=demo/api/upload&at=0",
        payload,
        "application/octet-stream",
    );
    expect(sent[0] == 200 and sent[1]["data"]["size"] == size, "its bytes are sent in one piece");
    done = post_bytes(
        f"http://127.0.0.1:{port}/__jac/files/{fid}/done?for=demo/api/upload",
        b"",
        "application/json",
    );
    expect(done[0] == 200 and done[1]["data"]["id"] == fid, "the file is finished");
    made = call(port, "upload", {"name": name, "doc": done[1]["data"]});
    expect(made[0] == 200, f"the upload is kept under the name {name}");
    return fid;
}
