graph layers {
    main | store | report;
}

graph import {
    store ++> main { s }
    report ++> main { r }
}
