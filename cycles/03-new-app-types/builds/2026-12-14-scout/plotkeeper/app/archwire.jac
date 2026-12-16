graph layers {
    main | assistant | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    include garden ++> assistant { load, clear, plantings_in, all_beds, helps }
    include garden ++> main { clear, plantings_in }
    include garden ++> questions { seed, add_bed, sow, water, UnknownName }
    garden ++> questions {
        Plant,
        Grows,
        Helps,
        Harms,
        Planting,
        Bed,
        plant_of,
        bed_of,
        plantings_in,
        all_plantings,
        all_plants,
        all_beds,
        days_between,
        find_bed,
        find_plant,
        room_left,
        clashes,
        helps,
        harms,
        used,
    }
    garden ++> main {
        UnknownName,
        Refused,
        Clash,
        check_day,
        load,
        save,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        sow,
        unplant,
        water,
        bed_of,
        plant_of,
        used,
        find_plant,
        find_bed,
    }
    questions ++> main {
        plural,
        show_beds,
        show_plants,
        show_pairs,
        show_plantings,
        show_water,
        show_harvest,
        show_fits,
        show_companions,
        show_affected,
    }
    assistant ++> main { chat }
    garden ++> assistant {
        GardenError,
        Clash,
        find_plant,
        find_bed,
        bed_of,
        plant_of,
        sow,
        unplant,
        water,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        save,
        used,
    }
    questions ++> assistant {
        plural,
        show_beds,
        show_plants,
        show_pairs,
        show_plantings,
        show_water,
        show_harvest,
        show_fits,
        show_companions,
        show_affected,
    }
}
