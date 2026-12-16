# expect: E2088
graph import {
    util ++> main { now }
}

with entry {
    print(1);
}
