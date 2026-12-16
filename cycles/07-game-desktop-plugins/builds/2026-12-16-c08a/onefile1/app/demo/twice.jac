"""Runs two instances of the demo server at once and checks they share one rate limit and see each other's uploads."""

import json;
import os;
import shutil;
import subprocess;
import sys;
import tempfile;
import time;
import urllib.error;
import urllib.request;

glob failed: list[str] = [];

obj Reply {
    has status: int,
        body: bytes;

    def data -> any;
}

obj Instance {
    has name: str,
        port: int,
        proc: any,
        log: str;

    def base -> str;
}

def expect(what: str, holds: bool);

def request(url: str, data: bytes | None, ctype: str = "application/json") -> Reply;

def call(at: Instance, name: str, args: dict[str, any]) -> Reply;

def started(name: str, program: str, port: int, data_dir: str, env: dict[str, str]) -> Instance;

def stop(them: list[Instance]);

def begun(at: Instance, size: int) -> tuple[str, int];

def put_piece(at: Instance, id: str, offset: int, piece: bytes) -> Reply;

def send(over: list[Instance], text: bytes) -> tuple[dict[str, any], int];

def shared_run(program: str, top: str, ports: list[int]);

def standard_run(program: str, top: str, ports: list[int]);

with entry:__main__ {
    machine = os.uname().machine.replace("arm64", "aarch64");
    system = "macos" if sys.platform == "darwin" else sys.platform;
    program = os.path.abspath(
        sys.argv[1] if len(sys.argv) > 1 else f"dist/demo-{system}-{machine}"
    );
    ports = [int(p) for p in sys.argv[2:4]] if len(sys.argv) > 3 else [9981, 9982];
    if not os.path.exists(program) {
        print(f"no server program at {program}: build it with `neojac build demo`, or name it");
        sys.exit(2);
    }
    top = tempfile.mkdtemp(prefix="demo-twice-");
    try {
        shared_run(program, top, ports);
        standard_run(program, top, ports);
    } finally {
        shutil.rmtree(top, ignore_errors=True);
    }
    if failed {
        print(f"{len(failed)} failed");
        sys.exit(1);
    }
    print("every check held");
}
