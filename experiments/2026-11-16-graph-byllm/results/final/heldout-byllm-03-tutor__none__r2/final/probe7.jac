import from jaclang.byllm.lib { MockLLM }

glob a1 = MockLLM(outputs=["x"], model_name="m");
glob a2 = MockLLM(outputs=["x"], name="m");
glob a3 = MockLLM(outputs=["x"], stream=False);
glob a4 = MockLLM(outputs=["x"], seed=1);
glob a5 = MockLLM(outputs=["x"], history=[]);
glob a6 = MockLLM(outputs=["x"], verbose=True);
glob a7 = MockLLM(outputs=["x"], delay=0);
glob a8 = MockLLM(outputs=["x"], calls=[]);
glob a9 = MockLLM(outputs=["x"], raise_on_empty=True);
glob a10 = MockLLM(outputs=["x"], responses=["x"]);
