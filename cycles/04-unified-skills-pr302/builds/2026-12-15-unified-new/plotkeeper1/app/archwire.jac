graph layers {
    garden | questions | assistant | cli | main;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> questions {
        Planting,
        Plant,
        Helps,
        plantings,
        plant_of,
        bed_of,
        days_from,
        find_bed,
        find_plant,
        plantings_in,
        plants,
        harm_with,
        helps,
        day_text,
        used_room,
        planting_text,
    }
    garden ++> cli {
        UnknownName,
        BadRequest,
        Conflict,
        parse_day,
        beds_text,
        add_bed,
        find_bed,
        remove_bed,
        plants_text,
        add_plant,
        pairs_text,
        add_pair,
        save_garden,
        plantings_text,
        plant_in,
        planting_text,
        find_plant,
        unplant,
        record_watering,
        load_garden,
    }
    include garden ++> questions { add_bed, load_garden, plant_in, record_watering }
    include garden ++> assistant { beds, load_garden, plant_of, plantings }
    include garden ++> cli { beds, helps, plantings }
    questions ++> cli { water_text, harvest_text, fits_text, affected_text }
    garden ++> assistant {
        Conflict,
        beds_text,
        plants_text,
        pairs_text,
        plantings_text,
        plant_in,
        planting_text,
        unplant,
        find_plant,
        find_bed,
        record_watering,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        save_garden,
        day_text,
    }
    questions ++> assistant { water_text, harvest_text, fits_text, affected_text }
    assistant ++> cli { start_chat }
    cli ++> main { run_cli }
}
