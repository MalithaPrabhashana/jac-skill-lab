graph layers {
    main | assistant | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    assistant ++> main { chat }
    include garden ++> assistant { open_garden, plantings_in }
    include garden ++> main { plantings_in, plant_of, helps }
    include garden ++> questions { open_garden, add_bed, plant_in, water, UnknownName }
    questions ++> assistant {
        describe_water,
        describe_harvest,
        describe_fits,
        describe_affected,
        clashing_plants,
    }
    garden ++> assistant {
        Clash,
        GardenError,
        save_garden,
        describe_beds,
        describe_plants,
        describe_pairs,
        describe_planting,
        add_bed,
        remove_bed,
        resize_bed,
        add_plant,
        add_pair,
        plant_in,
        unplant,
        water,
        find_bed,
        find_plant,
        plural,
    }
    garden ++> questions {
        Plant,
        Planting,
        Bed,
        plant_of,
        bed_of,
        all_plantings,
        plantings_in,
        plural,
        helps,
        clashes,
        all_plants,
        find_bed,
        find_plant,
        room_used,
    }
    questions ++> main { describe_water, describe_harvest, describe_fits, describe_affected }
    garden ++> main {
        open_garden,
        save_garden,
        default_path,
        GardenError,
        describe_beds,
        describe_plants,
        describe_pairs,
        describe_planting,
        add_bed,
        remove_bed,
        resize_bed,
        add_plant,
        add_pair,
        plant_in,
        unplant,
        water,
        find_plant,
        find_bed,
        Clash,
        plural,
    }
}
