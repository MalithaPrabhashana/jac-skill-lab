graph layers {
    main | app.view | core.clock | core.shared;
}

graph spaces {
    space cli: native { entry main; }

    app cli { run cli; }
}

graph import {
    core.clock ++> app.view { Tick, now as current }
    core.clock as clk ++> main;
    include core.shared ++> main;
    app.view ++> main { render }
}
