graph layers {
    two_instances;
}

graph spaces {
    space checker: native { entry two_instances; }
    app two_instances { run checker; }
}
