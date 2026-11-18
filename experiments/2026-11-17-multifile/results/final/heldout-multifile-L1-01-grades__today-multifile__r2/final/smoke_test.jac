import from main { tally }
import from scoring.letters { Grade, Student, letter_for, honor_roll }

with entry:__main__ {
    print("no demo should have printed above this line");
    print(tally([]));
    print(honor_roll([]));
    try {
        letter_for(101);
        print("FAIL: no raise");
    } except ValueError {
        print("ok: raised for 101");
    }
    try {
        letter_for(-1);
        print("FAIL: no raise");
    } except ValueError {
        print("ok: raised for -1");
    }
    try {
        tally([Student(name="X", points=200)]);
        print("FAIL: no raise");
    } except ValueError {
        print("ok: tally raised for out-of-range");
    }
}
