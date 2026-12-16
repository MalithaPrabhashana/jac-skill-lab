"""Where planboard starts: it runs the command line it is given and exits with the command's status."""

import sys;

with entry:__main__ {
    result = run(sys.argv[1:]);
    for line in result.lines {
        print(line);
    }
    if result.error {
        print(result.error, file=sys.stderr);
    }
    sys.exit(result.code);
}
