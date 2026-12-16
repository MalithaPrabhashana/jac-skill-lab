import from stdjac { By, ByCall, ByTool }

obj Show(By) {
    has tools: list[ByTool] = [];

    def invoke(call: ByCall) -> any {
        print(self.tools[0].schema);
        return call.decode("ok");
    }
}

def plant(bed: str, count: int = 1) -> str {
    return bed;
}

sem plant = "Plant in a bed.";

def ask(q: str) -> str by Show(tools=[plant]);

with entry {
    ask("x");
}
