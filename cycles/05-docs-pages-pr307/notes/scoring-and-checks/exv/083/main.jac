graph import {
    lib.tools --> "lib/paint-brush" { default, brush }
    "lib/paint-brush" --> "routes/_layout" | main;
}
