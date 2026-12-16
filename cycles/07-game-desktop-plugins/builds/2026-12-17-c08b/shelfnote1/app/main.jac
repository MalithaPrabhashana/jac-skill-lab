"""Where Shelfnote starts: its windows, or with --serve only the server its pages call, to look at them in a browser."""

import sys;
import from stdjac { serve }

with entry:__main__ {
    if "--serve" in sys.argv[1:] {
        serve();
    } else {
        start();
    }
}
