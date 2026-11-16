import from jaclang.byllm.lib { MockLLM }
import jaclang.byllm.lib as byllm_lib;

with entry {
    print(byllm_lib.__file__);
    print([n for n in dir(byllm_lib) if not n.startswith("_")]);
}
