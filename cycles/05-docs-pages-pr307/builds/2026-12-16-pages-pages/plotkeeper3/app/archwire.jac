graph layers {
    main | assistant | views | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> views {
        Planting,
        Bed,
        plant_of,
        bed_of,
        used,
        free,
        plantings_in,
        beds,
        plants,
        pairs,
        needs_water,
        ready_to_harvest,
        find_bed,
        find_plant,
        what_fits,
        affected_by_removal,
    }
    garden ++> main {
        GARDEN_FILE,
        iso,
        BadName,
        Refused,
        load,
        save,
        add_bed,
        remove_bed,
        add_plant,
        relate,
        put,
        take_out,
        water,
        find_bed,
        find_plant,
        bed_of,
        plant_of,
        free,
    }
    assistant ++> main { chat }
    include garden ++> assistant { load, BadName }
    garden ++> assistant {
        Harmful,
        save,
        add_bed,
        remove_bed,
        add_plant,
        relate,
        put,
        take_out,
        water,
        find_bed,
        find_plant,
        bed_of,
        plant_of,
        free,
        today_iso,
    }
    views ++> assistant {
        beds_text,
        plants_text,
        pairs_text,
        water_text,
        harvest_text,
        fits_text,
        affected_text,
    }
    views ++> main {
        beds_text,
        plants_text,
        pairs_text,
        water_text,
        harvest_text,
        fits_text,
        affected_text,
    }
}
