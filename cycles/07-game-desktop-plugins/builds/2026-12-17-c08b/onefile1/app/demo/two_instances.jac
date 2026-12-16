"""Two instances of the demo server at once, each with its own data directory: do they share a limit and their uploads?"""

import base64;
import fcntl;
import json;
import os;
import subprocess;
import sys;
import time;
import urllib.error;
import urllib.request;
import from urllib.parse { quote }

glob FOR: str = "api/service/upload";

obj Reply {
    has status: int,
        body: bytes;
}

obj Instance {
    has name: str,
        port: int,
        proc: any,
        log: str;

    def url(path: str) -> str;
}

obj Checks {
    has title: str,
        failed: list[str] = [];

    def expect(what: str, ok: bool, detail: str = "");
}

def call(
    method: str, url: str, body: bytes | None = None, ctype: str = "application/json"
) -> Reply;
def data_of(r: Reply) -> any;
def project_home -> str;
def built(home: str) -> str;
def start(server: str, name: str, port: int, work: str, env: dict[str, str]) -> Instance;
def stop(i: Instance);
def ping(i: Instance) -> int;
def begin_file(i: Instance, size: int, ctype: str) -> tuple[str, int];
def send_piece(i: Instance, id: str, offset: int, piece: bytes) -> int;
def finish_file(i: Instance, id: str) -> dict[str, any];
def keep(i: Instance, doc: dict[str, any]) -> Reply;
def fetch(i: Instance, id: str) -> Reply;
def download(i: Instance, doc: dict[str, any]) -> Reply;
def sample(n: int, seed: int) -> bytes;
def check_shared(server: str, work: str, ports: tuple[int, int] = (9981, 9982)) -> Checks;
def check_standard(server: str, work: str, ports: tuple[int, int] = (9983, 9984)) -> Checks;

with entry:__main__ {
    home = project_home();
    server = sys.argv[1] if len(sys.argv) > 1 else built(home);
    work = os.path.join(home, ".jac", "two_instances");
    failed: list[str] = [];
    for c in [check_shared(server, work), check_standard(server, work)] {
        failed.extend(c.failed);
    }
    print("all checks passed" if len(failed) == 0 else f"{len(failed)} checks failed");
    sys.exit(0 if len(failed) == 0 else 1);
}
