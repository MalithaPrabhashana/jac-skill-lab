graph layers {
    main | model | chains | schedule;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}
