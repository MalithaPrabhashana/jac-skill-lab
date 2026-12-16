import threading;
import from stdjac { ByError, commit }

glob running: set[str] = set(),
     gone: set[str] = set(),
     turns: dict[str, threading.Lock] = {};

obj Stopped(Exception) {}

def is_running(n: Note) -> bool;
def stop_course(c: Course);
def step(c: Course, n: Note, stage: str, progress: float);
def fail(n: Note, why: str);
def read_scan(c: Course, n: Note, data: bytes) -> str;

def read_source(c: Course, n: Note) -> str;
def learn(c: Course, n: Note);
def work(c: Course, n: Note);
def start_reading(c: Course, n: Note);
