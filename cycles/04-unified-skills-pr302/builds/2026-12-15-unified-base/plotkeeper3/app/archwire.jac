graph layers {
    main | assistant | report | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> main {
        GardenError,
        HarmWarning,
        garden_path,
        load_garden,
        save_garden,
        add_bed,
        resize_bed,
        remove_bed,
        find_bed,
        add_plant,
        add_pair,
        sow,
        unplant,
        bed_of,
        plant_of,
        room_left,
        find_plant,
        mark_watered,
    }
    assistant ++> main { chat }
    garden ++> assistant {
        HarmWarning,
        load_garden,
        save_garden,
        sow,
        unplant,
        bed_of,
        plant_of,
        room_left,
        find_bed,
        find_plant,
        add_bed,
        resize_bed,
        remove_bed,
        add_plant,
        add_pair,
        mark_watered,
    }
    report ++> assistant {
        show_beds,
        show_plants,
        show_pairs,
        show_water,
        show_harvest,
        show_fit,
        show_affected,
        plural,
    }
    report ++> main {
        show_beds,
        show_bed,
        show_plants,
        show_pairs,
        show_water,
        show_harvest,
        show_fit,
        show_affected,
        plural,
    }
    garden ++> report {
        Planting,
        plant_of,
        bed_of,
        all_beds,
        used,
        room_left,
        plantings_in,
        find_bed,
        all_plants,
        all_pairs,
        find_plant,
        needs_water,
        water_due,
        ready_to_harvest,
        harvest_due,
        what_fits,
        affected_by_removal,
    }
}
