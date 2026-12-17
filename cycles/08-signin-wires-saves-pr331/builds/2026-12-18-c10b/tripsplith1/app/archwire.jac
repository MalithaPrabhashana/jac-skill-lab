graph layers {
    api | web | ui.parts | pages.index | pages.layout;
}

graph spaces {
    space api: native { api; }
    space site: browser { entry web; pages.* | ui.*; }

    app tripsplit { run api; serve site; }
}

graph import {
    ui.parts ++> pages.index { SignIn }
}
