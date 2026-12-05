#!/usr/bin/env python3
"""Package test: one hidden-exam app, several skill setups, n runs each, interleaved (A1 B1 C1 A2 ...)
so time-of-night effects hit every setup equally. Every run is judged by run_one.sh.
Resumable: runs that already have a result are skipped, so a larger --runs adds runs (lab/decide.py
says how many when a comparison is inconclusive).

Before each run: Docker and the model proxy must answer (one restart is tried), and the
experiment's total spend (students + judges) must be under the cap. Progress goes to
experiments/<exp>/logs/package_test.log; lab/package_report.py writes the report.

Usage: python3 lab/package_test.py <experiment> --task <task_path> --setup A=<arm> --setup B=<arm> ...
           [--runs 8] [--par 2] [--cap 60] [--model haiku]
"""
import argparse, concurrent.futures as cf, glob, json, os, subprocess, threading, time

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
lock = threading.Lock()


def log(exp, msg):
    line = f"{time.strftime('%H:%M:%S')} {msg}"
    print(line, flush=True)
    os.makedirs(os.path.join(LAB, "experiments", exp, "logs"), exist_ok=True)
    with open(os.path.join(LAB, "experiments", exp, "logs", "package_test.log"), "a") as f:
        f.write(line + "\n")


def spent(exp):
    total = 0.0
    for p in glob.glob(os.path.join(LAB, "experiments", exp, "results", "*", "*", "result.json")):
        r = json.load(open(p))
        total += float(r.get("cost_usd") or 0) + float((r.get("judge") or {}).get("cost_usd") or 0)
    return total


def healthy():
    ok = subprocess.run(["docker", "info"], capture_output=True).returncode == 0
    proxy = subprocess.run(["bash", "lab/llm_proxy.sh", "status"], cwd=LAB, capture_output=True, text=True).stdout.strip()
    return ok and bool(proxy)


def heal(exp):
    if healthy():
        return True
    log(exp, "infrastructure down; trying colima start and proxy start")
    subprocess.run(["colima", "start"], capture_output=True)
    subprocess.run(["bash", "lab/llm_proxy.sh", "start"], cwd=LAB, capture_output=True)
    time.sleep(10)
    return healthy()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("experiment")
    ap.add_argument("--task", required=True)
    ap.add_argument("--setup", action="append", required=True, help="NAME=arm")
    ap.add_argument("--runs", type=int, default=8)
    ap.add_argument("--par", type=int, default=2)
    ap.add_argument("--cap", type=float, default=60.0)
    ap.add_argument("--model", default="haiku")
    a = ap.parse_args()
    setups = [s.split("=", 1) for s in a.setup]
    env = dict(os.environ, SANDBOX_NET="jsl-llm", MODEL=a.model)
    stop = {"why": ""}

    def one(job):
        name, arm, i = job
        if glob.glob(os.path.join(LAB, "experiments", a.experiment, "results", name, f"*__{arm}__r{i}", "result.json")):
            return  # already done: rerunning with a larger --runs only adds the missing runs
        with lock:
            if stop["why"]:
                return
            if not heal(a.experiment):
                stop["why"] = "infrastructure stayed down"
                log(a.experiment, "STOP: " + stop["why"])
                return
            s = spent(a.experiment)
            if s >= a.cap:
                stop["why"] = f"spend ${s:.2f} reached the ${a.cap:.0f} cap"
                log(a.experiment, "STOP: " + stop["why"])
                return
            log(a.experiment, f"start {name} r{i} ({arm}), spent so far ${s:.2f}")
        subprocess.run(["bash", "lab/run_one.sh", a.experiment, name, a.task, arm, str(i)], cwd=LAB, env=env,
                       capture_output=True, text=True)
        hits = glob.glob(os.path.join(LAB, "experiments", a.experiment, "results", name, f"*__{arm}__r{i}", "result.json"))
        if not hits:
            log(a.experiment, f"done  {name} r{i}: NO RESULT")
            return
        r = json.load(open(hits[0]))
        j = r.get("judge") or {}
        log(a.experiment, f"done  {name} r{i}: {j.get('passed')}/{j.get('total')} checks, served={j.get('served')}, "
                          f"opened={r.get('skills_loaded')}, ${float(r.get('cost_usd') or 0) + float(j.get('cost_usd') or 0):.2f}")

    jobs = [(name, arm, i) for i in range(1, a.runs + 1) for (name, arm) in setups]
    log(a.experiment, f"package test: {len(jobs)} runs, setups {setups}, cap ${a.cap}, model {a.model}")
    with cf.ThreadPoolExecutor(a.par) as ex:
        list(ex.map(one, jobs))
    log(a.experiment, f"finished; total spend ${spent(a.experiment):.2f}" + (f"; stopped early: {stop['why']}" if stop["why"] else ""))
    subprocess.run(["python3", "lab/package_report.py", a.experiment, "--task", a.task] + sum([["--setup", s] for s in a.setup], []),
                   cwd=LAB)


if __name__ == "__main__":
    main()
