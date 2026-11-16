import from jaclang.byllm.lib { MockLLM }
import inspect;

with entry {
    print(inspect.signature(MockLLM.__init__));
    print(inspect.signature(MockLLM.invoke));
    print(inspect.getsource(MockLLM));
}
