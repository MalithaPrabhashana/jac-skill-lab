graph layers {
    main | cli | assistant | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    cli ++> main { run }
    assistant ++> cli { has_key, chat }
    garden ++> cli {
        GARDEN_FILE,
        WrongName,
        BadValue,
        Refused,
        parse_day,
        load_garden,
        save_garden,
        all_beds,
        all_plants,
        find_bed,
        find_plant,
        describe_bed,
        add_bed,
        remove_bed,
        add_plant,
        all_pairs,
        pairs_of,
        add_pair,
        plant_in,
        bed_of,
        plant_of,
        used,
        unplant,
        record_watering,
    }
    garden ++> questions {
        WrongName,
        Planting,
        all_beds,
        all_plants,
        find_bed,
        find_plant,
        plantings_in,
        plant_of,
        bed_of,
        used,
        helps,
        conflicts,
    }
    garden ++> assistant {
        parse_day,
        all_beds,
        describe_bed,
        find_bed,
        all_plants,
        all_pairs,
        pairs_of,
        find_plant,
        add_bed,
        save_garden,
        remove_bed,
        add_plant,
        add_pair,
        conflicts,
        plant_in,
        used,
        unplant,
        record_watering,
    }
    include garden ++> questions { seed_garden, add_bed, plant_in, record_watering }
    include garden ++> assistant { WrongName, load_garden, plantings_in }
    questions ++> cli { needs_water, ready_to_harvest, room_in, fits, affected }
    questions ++> assistant { needs_water, ready_to_harvest, room_in, fits, affected }
}
