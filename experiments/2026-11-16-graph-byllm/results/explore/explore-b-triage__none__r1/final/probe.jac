import from jaclang.byllm.lib { MockLLM }
import inspect;

with entry {
    print(inspect.getfile(MockLLM));
    print(MockLLM.__mro__);
}
