"""Runs two instances of the demo app at once, and checks they share one greeting limit and each other's uploads.

Run it from this directory, with the demo app beside it as `../demo` or named by DEMO_DIR.
"""

import json;
import os;
import shutil;
import subprocess;
import sys;
import tempfile;
import time;
import urllib.error;
import urllib.request;

glob PORT_A: int = 10010,
     PORT_B: int = 10011,
     failures: list[str] = [];

def expect(ok: bool, what: str);

def send(req: any) -> tuple[int, any];

def call(port: int, name: str, args: dict[str, any]) -> tuple[int, any];

def post_bytes(url: str, body: bytes, ctype: str) -> tuple[int, any];

def fetch(url: str) -> tuple[int, bytes];

def is_up(port: int) -> bool;

def upload_file(port: int, name: str, payload: bytes) -> str;

with entry:__main__ {
    demo_dir = os.environ.get("DEMO_DIR", os.path.abspath(os.path.join(os.getcwd(), "..", "demo")));
    work = tempfile.mkdtemp(prefix="two-instances-");
    binary = os.path.join(work, "demo");
    built = subprocess.run(
        ["neojac", "build", "demo", "-o", binary], cwd=demo_dir, capture_output=True, text=True
    );
    if built.returncode != 0 {
        print(built.stdout, built.stderr);
        sys.exit(1);
    }
    data = os.path.join(work, "data");
    procs: list[any] = [];
    try {
        for port in [PORT_A, PORT_B] {
            env: dict[str, str] = dict(os.environ);
            env["JAC_DEMO_DATA"] = data;
            env["JAC_DEMO_LISTEN"] = f"127.0.0.1:{port}";
            log = open(os.path.join(work, f"instance-{port}.log"), "w");
            procs.append(subprocess.Popen([binary], env=env, stdout=log, stderr=subprocess.STDOUT));
        }
        for n in range(120) {
            if is_up(PORT_A) and is_up(PORT_B) {
                break;
            }
            time.sleep(0.5);
        }
        expect(is_up(PORT_A) and is_up(PORT_B), "both instances are listening");

        first = call(PORT_A, "greet", {"name": "amy"});
        second = call(PORT_A, "greet", {"name": "amy"});
        third = call(PORT_B, "greet", {"name": "amy"});
        fourth = call(PORT_B, "greet", {"name": "amy"});
        fifth = call(PORT_A, "greet", {"name": "amy"});
        expect(first[0] == 200 and second[0] == 200, "instance A allows two greetings");
        expect(
            third[0] == 200, "instance B allows the third greeting, which is the limit's third use"
        );
        expect(
            fourth[0] == 429 and fourth[1]["kind"] == "rejected",
            "instance B refuses a fourth, past the shared limit",
        );
        expect(fifth[0] == 429, "instance A refuses too: the count is shared");

        payload = b"hello from instance a\n";
        fid = upload_file(PORT_A, "note", payload);
        got = fetch(f"http://127.0.0.1:{PORT_B}/__jac/files/{fid}");
        expect(
            got[0] == 200 and got[1] == payload, "instance B reads the file instance A uploaded"
        );

        listed = call(PORT_B, "names", {});
        expect(
            listed[0] == 200 and "note" in listed[1]["data"], "instance B lists the upload by name"
        );

        fetched = call(PORT_B, "download", {"name": "note"});
        expect(
            fetched[0] == 200 and fetched[1]["data"]["id"] == fid,
            "instance B downloads the upload by name",
        );
        expect(
            fetch(f"http://127.0.0.1:{PORT_B}/__jac/files/{fid}")[1] == payload,
            "the download's bytes are the upload's",
        );

        expect(
            os.path.exists(os.path.join(data, "shared.db")),
            "both instances keep their counts and files in one shared.db",
        );
    } finally {
        for p in procs {
            p.terminate();
            p.wait(timeout=15.0);
        }
    }
    print(f"{len(failures)} failed; work kept in {work}");
    if len(failures) > 0 {
        sys.exit(1);
    }
}
