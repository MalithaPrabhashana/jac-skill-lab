import from jaclang.byllm.lib { MockLLM }
import inspect;

with entry {
    mod = inspect.getmodule(MockLLM);
    print(inspect.getsource(mod));
}
