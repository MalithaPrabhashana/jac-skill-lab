import subprocess;
import from jaclang.comptime { reads }
import from stdjac { ByTool }

glob posted: list[str] = [];

@reads
def read_file(path: str) -> str {
    shown = subprocess.run(["git", "show", "HEAD:" + path], capture_output=True, text=True);
    return shown.stdout;
}

def post_comment(body: str) -> str {
    posted.append(body);
    return "posted";
}

with entry {
    tools: list[ByTool] = [read_file, post_comment];
    print([(t.name, t.alone) for t in tools]);
}
