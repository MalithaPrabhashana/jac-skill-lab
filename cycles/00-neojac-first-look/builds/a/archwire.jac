graph layers {
    layer tasks { main | store; }
}

graph spaces {
    space tasks: native { entry main; }

    app tasks { run tasks; }
}

graph import {
    store ++> main { Store }
}
