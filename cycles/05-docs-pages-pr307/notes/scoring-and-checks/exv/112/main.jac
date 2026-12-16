# expect: E1574 x2, E1053, E5090
import from stdjac { ByChoice, ByChooser }

node Stop {}

edge Road: Stop --> Stop {}

obj First(ByChooser) {
    def choose(choice: ByChoice) -> list[int] {
        return [0];
    }
}

obj Guess {}

walker Tour {
    can at_stop with Stop entry {
        visit here by First();
        visit [edge -->] by First();
        visit [-->] by Guess();
    }

    can on_road with Road entry {
        visit [-->] by First();
    }
}
