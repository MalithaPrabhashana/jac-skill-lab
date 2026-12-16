graph layers {
    main | assistant | views | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> views {
        Bed,
        Planting,
        plant_of,
        bed_of,
        used,
        plantings_in,
        beds,
        plants,
        pairs,
        find_bed,
    }
    garden ++> questions {
        Planting,
        plant_of,
        bed_of,
        all_plantings,
        find_bed,
        find_plant,
        plants,
        plantings_in,
        conflicts,
        helps,
        harms,
        Helps,
        NotFound,
    }
    questions ++> views {
        needs_water,
        water_due,
        ready,
        harvest_day,
        soon,
        fits,
        removal_starts,
        affected,
    }
    garden ++> main {
        GARDEN_FILE,
        NotFound,
        Refused,
        Conflict,
        load,
        save,
        today,
        add_bed,
        remove_bed,
        add_plant,
        relate,
        put,
        take,
        water,
        find_bed,
        find_plant,
        check_day,
    }
    views ++> main {
        show_beds,
        show_plants,
        show_pairs,
        describe_planting,
        plural,
        show_water,
        show_harvest,
        show_fits,
        show_affected,
    }
    assistant ++> main { chat }
    views ++> assistant {
        show_beds,
        show_plants,
        show_pairs,
        show_water,
        show_harvest,
        show_fits,
        show_affected,
        describe_planting,
    }
    garden ++> assistant {
        NotFound,
        Refused,
        Conflict,
        save,
        today,
        add_bed,
        remove_bed,
        add_plant,
        relate,
        put,
        take,
        water,
        find_bed,
        find_plant,
    }
}
