graph layers {
    """What the program stands on: the clock, and the machine it runs on.

    Nothing here prints or draws. A module goes in `machine` when what it does
    differs from one system to another."""
    layer platform {
        core.clock;

        """What differs from one system to another."""
        layer machine { core.host | core.posix | core.shared | core.win | core.wasm; }
    }

    """What the shop keeps: its items and their prices, the stock, the carts and the orders."""
    layer store { data.items | data.prices | data.stock | data.carts | data.orders; }

    """What the shop shows: its pages, and what they are drawn with."""
    layer screen { app.view | app.menu | app.cart | app.search | app.theme; }

    main;
}

graph import {
    """The program and its view read the platform, and the platform reads neither."""
    edge Core: platform --> screen | main;
    edge Time: core.clock --> machine;
    edge Machine: machine --> main;

    core.clock ++> app.view | main { now }
    core.clock ++> core.host { now }
    core.host ++> main { host_name }
}
