"""The two-instance check: two api processes that share no folder, only the plugins' SQLite file, share limits and files.

It builds the api app (or takes its executable as its one argument), starts it twice on ports
10001 and 10002 with a data directory each, gives the shared plugins one sqlshare.db for both
(JAC_LIMITS_PATH, JAC_FILES_PATH), and checks over HTTP: calls to the limited `hello` are counted
together, a file whose pieces were sent to both is read whole from either, and a file begun and
not finished is served by neither. It stops both instances by their process ids, and exits 0
when every check holds. Run with JAC_LIMITS=memory_limits JAC_FILES=local_files, it shows
neojac's standard plugins failing the same checks.
"""

import json;
import os;
import shutil;
import subprocess;
import sys;
import time;
import urllib.error;
import urllib.request;

glob PORTS: list[int] = [10001, 10002];

glob UPLOAD: str = "api/svc/upload";

obj Reply {
    has status: int,
        body: bytes;

    def data -> any;
}

obj Instance {
    has name: str,
        port: int,
        data_dir: str,
        log: str,
        proc: any = None;

    def base -> str;
    def start(exe: str, shared_db: str);
    def wait_ready(seconds: float);
    def stop;
    def get(path: str) -> Reply;
    def post(path: str, body: bytes, ctype: str = "application/json") -> Reply;
    def call(name: str, args: dict[str, any]) -> Reply;
}

glob failures: list[str] = [];

def expect(what: str, ok: bool, detail: str = "");
def api_executable(project_dir: str) -> str;
def check_limits(a: Instance, b: Instance);
def send_file(
    begin_at: Instance, others: list[Instance], data: bytes, finish: bool
) -> dict[str, any];
def check_files(a: Instance, b: Instance);
def main -> int;

with entry:__main__ {
    sys.exit(main());
}
