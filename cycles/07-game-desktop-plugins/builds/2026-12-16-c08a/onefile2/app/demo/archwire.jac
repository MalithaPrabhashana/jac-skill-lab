graph layers {
    service | checker;
}

graph spaces {
    space demo: native { service; }
    space pair: native { entry checker; }

    app demo { run demo; }
    app twoinstances { run pair; }
}
