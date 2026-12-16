"""Where Focusdesk starts: its window, or with `serve` its page at an address for a browser.

`focusdesk serve [host:port]` is for working on the app and testing it without a window."""

import sys;
import from stdjac { serve, show }

with entry {
    asked = sys.argv[1:len(sys.argv)];
    if len(asked) > 0 and asked[0] == "serve" {
        serve(asked[1] if len(asked) > 1 else "127.0.0.1:9741");
    } else {
        show();
    }
}
