import from stdjac { plugin }
import from greeting.contract { Greeter }

def greeter -> dyn Greeter {
    g: dyn Greeter = plugin("greeting");
    return g;
}
