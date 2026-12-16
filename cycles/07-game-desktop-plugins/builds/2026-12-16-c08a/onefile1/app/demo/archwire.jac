graph layers {
    server | twice;
}

graph spaces {
    space api: native { server; }
    space checker: native { entry twice; }

    app demo { run api; }
    app check { run checker; }
}
