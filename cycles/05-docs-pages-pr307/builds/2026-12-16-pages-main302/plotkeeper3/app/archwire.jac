graph layers {
    main | assistant | views | questions | store | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> assistant {
        UnknownName,
        Refused,
        find_plant,
        find_bed,
        conflicts,
        put,
        used,
        take_out,
        record_watering,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
    }
    store ++> assistant { save }
    views ++> assistant {
        show_beds,
        show_plants,
        show_pairs,
        show_water,
        show_harvest,
        show_fits,
        show_affected,
    }
    assistant ++> main { chat }
    garden ++> [
        store {
            clear,
            seed,
            Plant,
            Bed,
            Planting,
            Holds,
            Of,
            Harms,
            add_pair,
            find_plant,
            plants,
            helps,
            beds,
            plantings_in,
            kind_of,
        },
        views {
            Planting,
            find_bed,
            Harms,
            kind_of,
            bed_of,
            plantings_of,
            beds,
            used,
            plantings_in,
            plants,
            find_plant,
            helps,
            helped_by,
            enemies,
        },
        questions {
            Planting,
            Plant,
            beds,
            plants,
            plantings_in,
            kind_of,
            bed_of,
            helps,
            helped_by,
            used,
            conflicts,
            find_bed,
            find_plant,
            plantings_of,
        },
        main {
            iso,
            Refused,
            UnknownName,
            add_bed,
            remove_bed,
            add_plant,
            add_pair,
            put,
            kind_of,
            bed_of,
            take_out,
            find_plant,
            find_bed,
            record_watering,
        },
    ]
    questions ++> views { needs_water, ready_to_harvest, fits, affected }
    store ++> main { garden_file, load, save }
    views ++> main {
        show_beds,
        show_plants,
        show_pairs,
        show_water,
        show_harvest,
        show_fits,
        show_affected,
    }
    include garden ++> [
        assistant { seed, beds },
        main { clear, used },
        questions { seed, add_bed, put, record_watering },
        store { add_bed, add_plant, find_bed, put, record_watering },
    ]
}
