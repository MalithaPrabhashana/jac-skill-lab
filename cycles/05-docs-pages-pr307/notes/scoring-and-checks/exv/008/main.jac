graph spaces {
    space api: native { svc; }
    space site: browser { pages.*; }

    app web { run api; serve site; }
}

graph import {
    svc ++> pages.index { greet }
}
