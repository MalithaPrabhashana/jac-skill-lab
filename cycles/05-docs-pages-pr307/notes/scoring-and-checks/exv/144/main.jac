graph spaces {
    space boot: bare { entry main; }
    space api: native { svc; }

    app both { run boot, api; }
}
