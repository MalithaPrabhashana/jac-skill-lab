"""Where planboard starts: it runs the command line and exits with the command's status."""
import sys;

with entry:__main__ {
    result = run_cli(sys.argv[1:]);
    for line in result.out {
        print(line);
    }
    for line in result.err {
        print(line, file=sys.stderr);
    }
    sys.exit(result.code);
}
