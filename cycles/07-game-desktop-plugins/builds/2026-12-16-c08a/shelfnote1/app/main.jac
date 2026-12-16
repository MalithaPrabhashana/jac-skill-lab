"""Where Shelfnote starts: it opens the library, serves the windows' pages, and shows the main window."""

import os;
import sys;
import threading;
import webwindow;
import from stdjac { serve, stop_serving }

glob heard_at: str = "",
     listening: threading.Event = threading.Event();

def listened(at: str);

def serves;

with entry:__main__ {
    threading.Thread(target=serves, daemon=True).start();
    if not listening.wait(30.0) {
        print("shelfnote: the pages could not be served", file=sys.stderr);
        sys.exit(1);
    }
    start(data_home(), f"http://{heard_at}");
    print(f"shelfnote: pages at http://{heard_at}/, data in {library.home}", flush=True);
    try {
        open_main();
    } except OSError as e {
        print(f"shelfnote: no window: {e}", file=sys.stderr);
        sys.exit(1);
    }
    webwindow.run();
    stop_serving();
}
