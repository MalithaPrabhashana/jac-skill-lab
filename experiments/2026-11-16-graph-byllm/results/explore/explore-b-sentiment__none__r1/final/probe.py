import jaclang
print("jaclang:", jaclang.__file__)
try:
    import byllm
    print("byllm:", byllm.__file__)
except ImportError as e:
    print("byllm import error:", e)
try:
    from jaclang.byllm.lib import MockLLM
    print("found jaclang.byllm.lib.MockLLM")
except ImportError as e:
    print("jaclang.byllm.lib import error:", e)
