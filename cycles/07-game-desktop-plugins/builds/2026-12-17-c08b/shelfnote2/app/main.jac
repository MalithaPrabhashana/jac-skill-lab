"""Where Shelfnote starts: it hands over to the shell, which shows the windows until the last is closed."""

import sys;

with entry:__main__ {
    sys.exit(launch(sys.argv[1:len(sys.argv)]));
}
