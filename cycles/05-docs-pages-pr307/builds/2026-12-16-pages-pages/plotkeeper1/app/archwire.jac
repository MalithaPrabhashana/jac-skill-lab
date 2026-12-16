graph layers {
    main | garden | questions | assistant;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> main {
        set_today,
        open_garden,
        save,
        UnknownName,
        Refused,
        beds_text,
        plants_text,
        pairs_text,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        sow,
        uproot,
        water_bed,
        find_bed,
        find_plant,
        describe,
        bed_of,
    }
    garden ++> questions {
        Planting,
        UnknownName,
        today,
        all_plantings,
        all_plants,
        plantings_in,
        plant_of,
        bed_of,
        helps,
        clashes_in,
        used_room,
        water_due,
        harvest_due,
        describe,
        find_bed,
        find_plant,
    }
    garden ++> assistant {
        Harmful,
        today,
        save,
        beds_text,
        plants_text,
        pairs_text,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        sow,
        uproot,
        water_bed,
        find_bed,
        find_plant,
        describe,
        bed_of,
    }
    questions ++> main | assistant { water_text, harvest_text, fits_text, affected_text }
    assistant ++> main { converse }
    include garden ++> questions {
        open_garden,
        set_today,
        add_bed,
        add_plant,
        add_pair,
        sow,
        water_bed,
    }
    include garden ++> assistant { open_garden, UnknownName }
}
