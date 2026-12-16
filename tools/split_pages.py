#!/usr/bin/env python3
"""Make docs/v1-split from docs/v0-0.6.7: seven pages over 30 KB regrouped into parts.
    python3 tools/split_pages.py
Same design as the cost experiment's tools/group_pages.py: each page keeps a short index under
its old name, and no sentence is rewritten. Added here: links are repointed to the part that
now holds their target, and the result is checked (no line lost, no link newly broken)."""
import os, re, shutil, posixpath
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC, DST = os.path.join(ROOT, "docs", "v0-0.6.7"), os.path.join(ROOT, "docs", "v1-split")
# page -> [(part, title, what you open it for, [section or (section, [sub-sections or "intro"])])]
PLAN = {
 "apps/server": [
  ("writing-endpoints", "Endpoints", "writing an endpoint, streaming a reply, knowing the caller", ["The shortest server", "Endpoints", "Calls at once"]),
  ("signing-in", "Signing in", "how callers sign in, and what the app serves for it", [("Signing in", ["intro", "A program that shows no page", "Checked addresses and new passwords", "The sign-in pages"])]),
  ("accounts-plugin", "The accounts plugin", "usernames and passwords: the standard plugin, its settings and its mail", [("Signing in", ["The accounts plugin", "The mail an app sends"])]),
  ("restspec-paths", "A path of its own: @restspec", "serving a function at a URL you choose", ["A path of its own: @restspec"]),
  ("limits-schedules-jobs", "Limits, schedules and jobs", "rate limits (@limit), timed functions (@schedule), long work (@job)", ["Limits: @limit", "Scheduled functions: @schedule", "Jobs: @job"]),
  ("operating", "Operating a server", "pages of other origins, what the server will read, environment variables", ["Pages of other origins", "What the server will and will not read", "Environment variables"]),
 ],
 "apps/pages": [
  ("routes-and-layout", "Routes and layout", "setting up pages: routes, the layout, the entry, the HTML shell, files, npm and style sheets", ["The shortest site", "Routes", "The layout", "The entry", "The HTML shell", "Files a page serves", "npm packages and style sheets", "What is rejected"]),
  ("server-and-sign-in", "Calling the server and signing in", "calling the server from a page (@jac/runtime), and signing a user in", ["@jac/runtime", "Calling the server", "Signing in"]),
  ("app-arrangement", "The app's arrangement", "asking which arrangement of the app a page is in", ["The app's arrangement"]),
 ],
 "language/by-and-sem": [
  ("by-functions", "`by` functions and `sem`", "declaring a function a model answers, `sem` strings, a `by` function that streams, what is rejected", ["Syntax", "What a `by` function does", "What `sem` strings are read by", "A `by` function that streams", "What is rejected", "Differences from Python and from the reference design", "See also"]),
  ("by-tools", "Tools", "giving the model tools: @reads, whole parameters, files, the result type", ["Tools"]),
  ("asking-a-model", "Asking a model: `llm`", "the arguments of llm(), rounds of tool calls, streaming, conversations, what a call used", [("Asking a model: `llm`", ["intro", "Rounds of tool calls", "Streaming", "Conversations", "What a call used"])]),
  ("model-plugins", "The model plugins", "choosing the provider (Anthropic, OpenAI and others), more than one model, and writing a model plugin", [("Asking a model: `llm`", ["The model plugins", "More than one model", "Writing a model plugin"])]),
  ("answerers", "Writing an answerer: `By`", "an answerer of your own", ["Writing an answerer: `By`"]),
 ],
 "apps/hosts": [
  ("native", "Native, bare and browser spaces", "an app's program (serve, show), and where the language differs by host", ["native", "bare", "browser", "Where the language differs by host", "What is rejected"]),
  ("wasm", "wasm spaces", "a WebAssembly library or program in a page", ["wasm"]),
  ("node-cpython-hermes", "node, cpython and hermes spaces", "a Node space, a CPython space, both in a native app's process, and a phone app", ["node", "cpython", "Other hosts in a native app's process", "hermes"]),
  ("desktop", "Desktop apps", "an app in a window of its own, its arrangements and local users", ["Desktop apps"]),
 ],
 "apps/building": [
  ("commands-and-artifacts", "Commands and artifacts", "neojac build and run for apps, their options, what a build does, and what is in dist/", ["Commands", "An app's program takes a program's options", "What a build does", "Artifacts", "What goes wrong"]),
  ("running-and-dev", "Running and working on an app", "stopping an app, rebuilds, and neojac dev", ["Stopping an app", "Rebuilds", "Working on an app"]),
  ("deployment", "Arrangements and deployment values", "several arrangements in one artifact, values baked into it, and jac.toml for apps", ["Several arrangements in one artifact", "Deployment values"]),
 ],
 "toolchain/test": [
  ("running-tests", "Running tests", "neojac test, which modules it tests, what a run does, a test's own directory, and reading the output", ["The shortest example", "Forms and options", "Which modules are tested", "What a run does", "Reading the output", "-k: some of the tests", "-o: one runner, not run", "Exit statuses", "--target wasm32-wasi", "What goes wrong"]),
  ("processors-and-memory", "The processors and memory a run has", "how a run shares processors and memory, and a build killed for memory", ["The processors a run shares", "The memory a run has"]),
  ("other-suites", "A project's own suites", "running a project's pytest, npm and cargo suites", ["A project's own suites"]),
 ],
 "toolchain/build": [
  ("programs-and-options", "Programs and options", "what a program is, what a build does, its options, and what it writes", ["What a program is", "What a build does", "Options", "What it writes", "Several programs in one executable", "--gui, --icon, --monitor, --memory, --emit-ir, --explain", "How the runtime is found", "What goes wrong"]),
  ("release-target-cpu", "--release, --target and --cpu", "release builds, building for another platform, and a newer processor", ["--release", "--target: building for another platform", "--cpu: a newer processor"]),
  ("lib", "--lib and --c-archive", "a shared library with a C ABI, and the program's C modules as an archive", ["--lib: a shared library", "--c-archive: the program's C modules"]),
 ],
}
LINK = re.compile(r"\]\(([^)\s#]*)(#[^)\s]*)?\)")

def slug(h):
    return re.sub(r"\s", "-", re.sub(r"[^a-z0-9 _-]", "", h.lower()))

def split_at(text, marks):
    out, cur, head, fence = [], [], None, False
    for line in text.split("\n"):
        if line.lstrip().startswith("```"):
            fence = not fence
        if not fence and line.startswith(marks + " "):
            out.append((head, cur)); head, cur = line[len(marks) + 1:].strip(), []
        else:
            cur.append(line)
    out.append((head, cur))
    return out

def headings(text):
    fence, out = False, []
    for line in text.split("\n"):
        if line.lstrip().startswith("```"):
            fence = not fence
        m = None if fence else re.match(r"#{1,6} (.+)$", line)
        if m: out.append(slug(m.group(1).strip()))
    return out

def relink(text, was, now, home):
    """Repoint the links of a file that was at `was` and is now at `now` (page names, no .md)."""
    def fix(m):
        tgt, anchor = m.group(1), m.group(2) or ""
        if tgt and (not tgt.endswith(".md") or "://" in tgt):
            return m.group(0)
        page = posixpath.normpath(posixpath.join(posixpath.dirname(was), tgt))[:-3] if tgt else was
        if page in home and anchor[1:] in home[page]:
            page = home[page][anchor[1:]]
        if page == now:
            return f"]({anchor})" if anchor else m.group(0)
        return f"]({posixpath.relpath(page + '.md', posixpath.dirname(now) or '.')}{anchor})"
    out, fence = [], False
    for line in text.split("\n"):
        if line.lstrip().startswith("```"):
            fence = not fence
        out.append(line if fence else LINK.sub(fix, line))
    return "\n".join(out)

def broken(root):
    """Links to a page or a heading that is not there."""
    heads, bad = {}, []
    for d, _, fs in os.walk(root):
        for f in fs:
            if f.endswith(".md"):
                p = os.path.relpath(os.path.join(d, f), root)[:-3]
                heads[p] = headings(open(os.path.join(d, f)).read())
    for p in heads:
        fence = False
        for line in open(os.path.join(root, p + ".md")).read().split("\n"):
            if line.lstrip().startswith("```"):
                fence = not fence
            if fence: continue
            for m in LINK.finditer(line):
                tgt, anchor = m.group(1), (m.group(2) or "")[1:]
                if tgt and (not tgt.endswith(".md") or "://" in tgt): continue
                page = posixpath.normpath(posixpath.join(posixpath.dirname(p), tgt))[:-3] if tgt else p
                if page not in heads or (anchor and anchor not in heads[page]):
                    bad.append((p, m.group(0)))
    return bad

def main():
    if os.path.exists(DST): shutil.rmtree(DST)
    shutil.copytree(SRC, DST)
    home, moved, sizes = {}, {}, []   # page -> {anchor: page that now holds it}; new file -> page it came from
    for page, parts in PLAN.items():
        src = open(os.path.join(SRC, page + ".md")).read()
        front = re.match(r"---\n.*?\n---\n", src, re.S).group(0)
        secs = split_at(src[len(front):], "##"); intro = "\n".join(secs[0][1]).rstrip()
        title = re.search(r"^# (.+)$", intro, re.M).group(1)
        body = {h: lines for h, lines in secs[1:]}
        used, index_lines, home[page] = [], [], {}
        for part, ptitle, why, items in parts:
            out = [f"# {ptitle}", "", f"A part of `{page}` ({title}). Its other parts: `neojac docs {page}`.", ""]
            names = []
            for it in items:
                if isinstance(it, str):
                    out += [f"## {it}"] + body[it]; used.append((it, None)); names.append(it)
                else:
                    sec, want = it; sub = {(h or "intro"): l for h, l in split_at("\n".join(body[sec]), "###")}
                    if "intro" in want:
                        out += [f"## {sec}"] + sub["intro"]; names.append(sec)
                    for w in want:
                        if w == "intro": used.append((sec, "intro")); continue
                        out += [(f"### {w}" if "intro" in want else f"## {w}")] + sub[w]; used.append((sec, w))
                        if "intro" not in want: names.append(w)
            text = f"---\ndescription: {ptitle} - {why}. A part of {page}.\n---\n" + "\n".join(out).rstrip() + "\n"
            new = f"{page}/{part}"
            os.makedirs(os.path.join(DST, page), exist_ok=True)
            open(os.path.join(DST, new + ".md"), "w").write(text)
            moved[new] = page
            for a in headings(text)[1:]: home[page][a] = new
            index_lines.append(f"- `neojac docs {new}`: **{ptitle}**. For {why}. Holds: {'; '.join(names)}.")
        idx = front + intro + "\n\n## Parts\n\nThis page is in parts. Print the one you need:\n\n" + "\n".join(index_lines) + "\n"
        open(os.path.join(DST, page + ".md"), "w").write(idx)
        expect = []
        for h, lines in secs[1:]:
            subs = split_at("\n".join(lines), "###")
            expect += [(h, None)] if (h, None) in used else [(h, (s or "intro")) for s, _ in subs]
        assert sorted(map(str, expect)) == sorted(map(str, used)), (page, set(map(str, expect)) ^ set(map(str, used)))
    # repoint links everywhere, then check
    for d, _, fs in os.walk(DST):
        for f in fs:
            if not f.endswith(".md"): continue
            now = os.path.relpath(os.path.join(d, f), DST)[:-3]
            t = open(os.path.join(d, f)).read()
            t2 = relink(t, moved.get(now, now), now, home)
            if t2 != t: open(os.path.join(d, f), "w").write(t2)
    plain = lambda l: LINK.sub("]()", l).strip()
    for page, parts in PLAN.items():
        names = [page] + [f"{page}/{p[0]}" for p in parts]
        have = set()
        for n in names:
            t = open(os.path.join(DST, n + ".md")).read(); sizes.append((n, len(t.encode())))
            have |= set(plain(l) for l in t.split("\n"))
        src = open(os.path.join(SRC, page + ".md")).read()
        lost = [l for l in src.split("\n") if l.strip() and plain(l) not in have and not re.match(r"#{2,3} ", l)]
        assert not lost, (page, lost[:3])
    before, after = broken(SRC), broken(DST)
    print(f"{len(sizes)} files for {len(PLAN)} pages; every section placed once, no line lost")
    for n, b in sizes: print(f"   {b:6,d} bytes  {n}")
    print("largest:", max(b for _, b in sizes), "bytes")
    print(f"links to nothing: {len(before)} before, {len(after)} after")
    old = set(m for _, m in before)
    for p, m in after:
        if m not in old: print("   new:", p, m)

if __name__ == "__main__":
    main()
