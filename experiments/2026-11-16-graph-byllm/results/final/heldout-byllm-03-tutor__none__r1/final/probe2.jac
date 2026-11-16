import from jaclang.byllm.lib { MockLLM }

with entry {
    print(dir(MockLLM));
    print(MockLLM.__doc__);
    print(MockLLM.__init__.__doc__);
}
