"""A store that keeps the graph's rows in one JSON file of the app's data directory."""

import json;
import os;
import from common.contract { Host }
import from store.contract { Row, Store }

obj JsonStore(Store) {
    has file: str = "graph.json",
        indent: int = 0;
    has rows: dict[str, list[any]] postinit;
    has data_dir: str postinit;

    def postinit {
        self.rows = {};
        self.data_dir = "";
    }

    def kept_as -> str {
        return os.path.join(self.data_dir, self.file);
    }

    def open(host: dyn Host) {
        self.data_dir = host.data_dir();
        if os.path.exists(self.kept_as()) {
            with open(self.kept_as()) as f {
                self.rows = json.load(f);
            }
        }
    }

    # ... the rest of `Store`: types, shapes, of_type, rows, edges, mark, since, write,
    # every, root_of, roots, shared_root.
}
