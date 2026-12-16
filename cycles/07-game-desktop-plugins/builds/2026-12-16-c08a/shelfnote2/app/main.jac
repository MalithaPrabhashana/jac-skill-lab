"""Where Shelfnote starts: it opens the store, serves the windows' pages on loopback, and runs the windows."""

import secrets;
import sys;
import threading;
import webwindow;
import from stdjac { serve, stop_serving }

def listen -> str;

with entry:__main__ {
    books.open(data_dir());
    at = listen();
    try {
        start(f"http://{at}", secrets.token_urlsafe(24));
    } except OSError as e {
        print(f"shelfnote: no window: {e}", file=sys.stderr);
        sys.exit(1);
    }
    webwindow.run();
    stop_serving();
    books.close();
}
