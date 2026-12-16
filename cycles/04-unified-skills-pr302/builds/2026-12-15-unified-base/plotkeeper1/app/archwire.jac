graph layers {
    main | assistant | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> main {
        GARDEN_FILE,
        NotFound,
        Refused,
        BadValue,
        HarmfulNeighbours,
        today_text,
        parse_day,
        find_bed,
        find_plant,
        describe_planting,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        plant_in,
        remove_planting,
        mark_watered,
        load,
        save,
    }
    garden ++> questions {
        seed,
        sample_garden,
        add_bed,
        add_plant,
        add_pair,
        plant_in,
        mark_watered,
        NotFound,
        Bed,
        Planting,
        Helps,
        parse_day,
        beds,
        plants,
        find_bed,
        find_plant,
        plant_of,
        bed_of,
        plantings_in,
        all_plantings,
        used,
        helps,
        harms,
        harmful_neighbours,
        pairs,
        describe_planting,
    }
    garden ++> assistant {
        NotFound,
        sample_garden,
        load,
        used,
        harmful_neighbours,
        HarmfulNeighbours,
        today_text,
        parse_day,
        find_bed,
        find_plant,
        describe_planting,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        plant_in,
        remove_planting,
        mark_watered,
        save,
    }
    questions ++> main {
        water_text,
        harvest_text,
        fits_text,
        neighbours_text,
        affected_text,
        show_beds,
        show_bed,
        show_plants,
        show_pairs,
        show_plantings,
    }
    questions ++> assistant {
        water_text,
        harvest_text,
        fits_text,
        neighbours_text,
        affected_text,
        show_beds,
        show_bed,
        show_plants,
        show_pairs,
        show_plantings,
    }
    assistant ++> main { chat }
}
