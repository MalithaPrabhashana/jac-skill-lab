graph layers {
    service | two_instances;
}

graph spaces {
    space api: native { service; }
    space check: native { entry two_instances; }

    app api { run api; }
    app check { run check; }
}
