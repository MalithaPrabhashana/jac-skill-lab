# expect: E2083, E2196
node Dir {}

walker Wide {
    def go_on {
        visit [root -->];
    }

    can finish with exit {
        visit [-->];
    }
}

with entry {
    root spawn Wide();
}
