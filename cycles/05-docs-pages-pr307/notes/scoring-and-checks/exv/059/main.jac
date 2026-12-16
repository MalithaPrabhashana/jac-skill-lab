# expect: E0002
node Stop {
    has n: int = 0;
}

with entry {
    print(len([Stop()][?:Stop n == 0]));
}
