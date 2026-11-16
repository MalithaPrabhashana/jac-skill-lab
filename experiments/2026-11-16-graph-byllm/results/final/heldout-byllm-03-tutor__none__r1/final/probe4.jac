import from jaclang.byllm.lib { MockLLM }
import inspect;

with entry {
    print(inspect.getfile(MockLLM));
    print(inspect.getfile(type(MockLLM).__mro__[1]) if False else "x");
}
