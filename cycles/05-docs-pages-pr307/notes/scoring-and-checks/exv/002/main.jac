graph spaces {
    space api: native { svc; }
    space site: browser { entry web; pages.*; }

    app web { run api; serve site; }
    app desk { run site; }
}

graph spaces local {
    app desk { run site, api; }
}
