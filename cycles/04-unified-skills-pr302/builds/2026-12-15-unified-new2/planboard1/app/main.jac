"""Where planboard starts: it runs the command line and prints the reply."""

import sys;

with entry:__main__ {
    reply = run_cli(sys.argv[1:]);
    for line in reply.out {
        print(line);
    }
    for line in reply.err {
        print(line, file=sys.stderr);
    }
    sys.exit(reply.code);
}
