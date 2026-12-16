graph layers {
    svc | two_instances;
}

graph spaces {
    space api: native { svc; }
    space pair: native { entry two_instances; }

    app api { run api; }
    app two_instances { run pair; }
}
