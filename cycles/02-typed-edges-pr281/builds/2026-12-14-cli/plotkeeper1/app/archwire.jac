graph layers {
    main | assistant | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> questions { Garden, Bed, Plant, Planting }
    garden ++> assistant { Garden, GardenError, Refused, load_garden }
    garden ++> main { Garden, GardenError, WrongName, Refused, load_garden, parse_day }
    questions ++> assistant { water_text, harvest_text, fits_text, affected_text }
    questions ++> main { water_text, harvest_text, fits_text, affected_text }
    assistant ++> main { run_chat }
}
