graph layers {
    main | assistant | questions | store | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> store {
        all_plants,
        all_beds,
        plantings_in,
        plant_of,
        clear_garden,
        new_plant,
        new_bed,
        link,
        find_plant,
        seed_builtin,
        Planting,
        Holds,
        Of,
        Helps,
        Harms,
    }
    garden ++> questions {
        Planting,
        plant_of,
        all_beds,
        used,
        plantings_in,
        all_plants,
        find_plant,
        Helps,
        Harms,
        bed_of,
        all_plantings,
        parse_day,
        plants_in,
        conflicts,
        helps,
        find_bed,
        UnknownName,
    }
    garden ++> main {
        parse_day,
        today,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        plant_in,
        unplant,
        mark_watered,
        BadValue,
        UnknownName,
        Refused,
    }
    questions ++> main {
        beds_text,
        plants_text,
        pairs_text,
        water_text,
        harvest_text,
        fits_text,
        impact_text,
    }
    store ++> main { garden_file, load_garden, save_garden }
    store ++> assistant { save_garden }
    assistant ++> main { chat }
    questions ++> assistant {
        beds_text,
        plants_text,
        pairs_text,
        water_text,
        harvest_text,
        fits_text,
        impact_text,
    }
    garden ++> assistant {
        tidy,
        today,
        plant_in,
        Harmful,
        unplant,
        mark_watered,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
    }
    include garden ++> store {
        add_bed,
        plant_in,
        mark_watered,
        add_plant,
        add_pair,
        helps,
        used,
        find_bed,
    }
    include garden ++> questions { seed_builtin, add_bed, plant_in, mark_watered }
    include garden ++> assistant {
        seed_builtin,
        clear_garden,
        find_bed,
        plantings_in,
        used,
        UnknownName,
    }
    include store ++> assistant { load_garden }
}
