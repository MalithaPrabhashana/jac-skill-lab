"""Runs two instances of the built demo server at once and checks that they share one limit and each other's uploads.

Usage: checker <demo server program> [<work directory>]. Each instance has a data directory of its own,
so they share no folder; both are pointed at one SQLite file with JAC_LIMITS_PATH and JAC_FILES_PATH.
It then runs the two again under neojac's standard memory_limits and local_files, which must not share,
to show the check can fail. It prints each step and exits 1 if any did not go as expected.
"""

import base64;
import json;
import os;
import shutil;
import subprocess;
import sys;
import time;
import urllib.error;
import urllib.request;

glob PORTS: list[int] = [10001, 10002];

glob FAILURES: list[str] = [];

obj Instance {
    has name: str,
        port: int,
        proc: subprocess.Popen | None = None;

    def url(path: str) -> str;
}

def expect(what: str, ok: bool, got: any);

def request(url: str, body: bytes | None, ctype: str) -> tuple[int, bytes];

def call(inst: Instance, path: str, payload: any) -> tuple[int, any];

def ping(inst: Instance) -> int;

def begin(inst: Instance, size: int, ctype: str) -> tuple[str, int];

def put_piece(inst: Instance, id: str, at: int, piece: bytes) -> int;

def done(inst: Instance, id: str) -> any;

def raw(inst: Instance, id: str) -> tuple[int, bytes];

def sample(size: int) -> bytes;

def start(inst: Instance, binary: str, data_dir: str, extra: dict[str, str], log: str);

def stop(inst: Instance);

def run_round(binary: str, work: str, shared: bool);

with entry:__main__ {
    if len(sys.argv) < 2 {
        print("usage: checker <demo server program> [<work directory>]");
        sys.exit(2);
    }
    binary = os.path.abspath(sys.argv[1]);
    work = os.path.abspath(
        sys.argv[2] if len(sys.argv) > 2 else os.path.join(".jac", "twoinstances")
    );
    run_round(binary, work, True);
    run_round(binary, work, False);
    if len(FAILURES) > 0 {
        print(f"{len(FAILURES)} failed", flush=True);
        sys.exit(1);
    }
    print("all passed: two instances share one limit and each other's uploads", flush=True);
}
