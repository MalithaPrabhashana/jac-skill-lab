graph layers {
    """What the shop keeps: its items and the stock."""
    layer store { data.items | data.stock; }

    """What the shop shows: its pages."""
    layer screen { app.view | app.menu; }

    main;
}

graph import {
    edge Kept: store --> screen | main;
    edge Shown: screen --> main;

    data.items ++> data.stock | app.view { Item }
    data.stock ++> main { count }
    app.view ++> main { render }
    app.menu ++> main { menu }
}
