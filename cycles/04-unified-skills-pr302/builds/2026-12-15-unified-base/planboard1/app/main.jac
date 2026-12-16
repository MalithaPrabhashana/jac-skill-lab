"""Where planboard starts: it runs the command named on the command line and exits with its status."""
import sys;

with entry:__main__ {
    result = execute(sys.argv[1:]);
    for line in result.out {
        print(line);
    }
    for line in result.err {
        print(line, file=sys.stderr);
    }
    sys.exit(result.code);
}
