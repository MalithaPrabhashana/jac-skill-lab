graph layers {
    layer core { board | store | main; }
}

graph spaces {
    space cli: native { entry main; }

    app tasks { run cli; }
}

graph import {
    board ++> store { Task, Board }
    store ++> main { load, save }
}
