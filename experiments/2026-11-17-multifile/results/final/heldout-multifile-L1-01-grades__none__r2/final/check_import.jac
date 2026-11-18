import from main { tally }
import from scoring.letters { Grade, Student, letter_for, honor_roll }

with entry:__main__ {
    print("import ok, no demo output should appear above");
    print(tally([]));
    print(honor_roll([]));
    try {
        letter_for(101);
        print("ERROR: should have raised");
    } except ValueError as e {
        print("ValueError raised correctly:", e);
    }
}
