graph layers {
    """What the program stands on: the clock, and the machine it runs on."""
    layer platform { core.clock | core.host | core.posix; }

    """What the program shows."""
    layer screen { app.*; }

    main;
}

graph import {
    edge Core: platform --> screen | main;

    core.clock ++> app.view | main { now }
    core.clock ++> core.host { now }
    core.posix ++> core.host { posix_name }
    core.host ++> main { host_name }
}
