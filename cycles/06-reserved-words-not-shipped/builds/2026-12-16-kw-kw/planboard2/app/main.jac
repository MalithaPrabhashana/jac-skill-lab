"""Where planboard starts: it runs the command line, prints what the command said, and exits with its status."""
import sys;

with entry:__main__ {
    o = run_command(sys.argv[1:]);
    for line in o.out {
        print(line);
    }
    for line in o.err {
        print(line, file=sys.stderr);
    }
    sys.exit(o.status);
}
