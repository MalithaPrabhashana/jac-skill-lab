graph layers {
    main | assistant | views | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> [
        main {
            day,
            set_today,
            open_garden,
            add_bed,
            remove_bed,
            add_plant,
            add_pair,
            remove_pair,
            plant_in,
            remove_from,
            record_watering,
            find_bed,
            find_plant,
            bed_of,
            plant_of,
            UnknownName,
            Refused,
        },
        views {
            Plant,
            Helps,
            Harms,
            beds,
            plants,
            find_bed,
            find_plant,
            plantings_in,
            all_plantings,
            plant_of,
            used_room,
            describe_planting,
            Bed,
            bed_of,
            today,
            free_room,
            plants_in,
            water_due,
            harvest_due,
        },
        questions {
            Plant,
            Bed,
            Planting,
            plants,
            plants_in,
            plantings_in,
            all_plantings,
            plant_of,
            bed_of,
            helps,
            conflicts,
            water_due,
            harvest_due,
        },
    ]
    garden ++> assistant {
        today,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        remove_pair,
        plant_in,
        remove_from,
        record_watering,
        find_bed,
        find_plant,
        bed_of,
        plant_of,
        used_room,
    }
    views ++> assistant {
        beds_text,
        plants_text,
        pairs_text,
        plantings_text,
        water_text,
        harvest_text,
        fits_text,
        companions_text,
        affected_text,
    }
    assistant ++> main { chat }
    include garden ++> questions { open_garden, add_bed, plant_in, find_bed, find_plant }
    include garden ++> assistant { open_garden, HarmfulNeighbour }
    questions ++> views { needs_water, ready_to_harvest, good_fits, bad_fits, affected_by }
    views ++> main {
        beds_text,
        plants_text,
        pairs_text,
        plantings_text,
        water_text,
        harvest_text,
        fits_text,
        companions_text,
        affected_text,
    }
}
