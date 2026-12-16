"""Where planboard starts: it runs the command line it is given and exits with its status."""

import sys;

with entry:__main__ {
    outcome = run(sys.argv[1:]);
    if outcome.out {
        print(outcome.out);
    }
    if outcome.err {
        print(outcome.err, file=sys.stderr);
    }
    sys.exit(outcome.status);
}
