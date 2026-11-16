import from jaclang.byllm.lib { MockLLM }
import inspect;
import os;

with entry {
    path = inspect.getfile(MockLLM);
    dirpath = os.path.dirname(path);
    fp = os.path.join(dirpath, "README.md");
    with open(fp, "r") as f {
        print(f.read());
    }
}
