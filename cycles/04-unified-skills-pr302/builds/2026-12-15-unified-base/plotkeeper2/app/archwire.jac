graph layers {
    garden | questions | assistant | main;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> questions {
        Plant,
        Bed,
        Planting,
        Of,
        beds,
        plants,
        plantings_in,
        plant_of,
        bed_of,
        plants_in,
        room_left,
        helps,
        harms,
        find_bed,
        find_plant,
    }
    garden ++> main {
        GardenError,
        load_garden,
        save_garden,
        describe_beds,
        describe_plants,
        describe_pairs,
        add_bed,
        remove_bed,
        resize_bed,
        add_plant,
        add_pair,
        plant,
        unplant,
        water,
        bed_of,
        plant_of,
        room_left,
        find_plant,
        find_bed,
    }
    questions ++> main { describe_water, describe_harvest, describe_fits, describe_affected }
    garden ++> assistant {
        GardenError,
        HarmWarning,
        load_garden,
        save_garden,
        describe_beds,
        describe_plants,
        describe_pairs,
        add_bed,
        remove_bed,
        resize_bed,
        add_plant,
        add_pair,
        plant,
        unplant,
        water,
        bed_of,
        plant_of,
        room_left,
        find_plant,
        find_bed,
    }
    questions ++> assistant { describe_water, describe_harvest, describe_fits, describe_affected }
    assistant ++> main { chat_loop }
}
