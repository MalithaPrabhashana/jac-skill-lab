graph layers {
    main | plan | chains | schedule;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    include plan ++> main | chains | schedule;
    include chains ++> main | schedule;
    include schedule ++> main;
}
