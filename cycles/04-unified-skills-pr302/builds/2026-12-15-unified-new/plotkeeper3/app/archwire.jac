graph layers {
    garden | questions | main;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    questions ++> main { water_lines, water_due, water_bed, harvest_lines, fit_lines, companion_lines, affected_lines }
    garden ++> main {
        parse_day,
        use_today,
        bed_lines,
        add_bed,
        remove_bed,
        resize_bed,
        plant_lines,
        add_plant,
        pair_lines,
        add_pair,
        planting_lines,
        plant_in,
        describe_planting,
        unplant,
        open_garden,
        GARDEN_FILE,
        NotFound,
        Refused,
    }
}
