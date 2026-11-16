import sys
try:
    import jaclang
    print("jaclang", jaclang.__file__)
except Exception as e:
    print("no jaclang", e)
try:
    import byllm
    print("byllm", byllm.__file__)
except Exception as e:
    print("no byllm", e)
print(sys.path)
