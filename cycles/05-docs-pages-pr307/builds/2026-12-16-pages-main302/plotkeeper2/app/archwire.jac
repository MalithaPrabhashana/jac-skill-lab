graph layers {
    garden | questions | views | assistant | main;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> questions {
        NoSuchName,
        Plant,
        Planting,
        Helps,
        all_plantings,
        all_plants,
        bed_of,
        conflicts,
        find_bed,
        find_plant,
        helps,
        plant_of,
        plantings_in,
        plantings_of,
        room_left,
    }
    garden ++> views {
        all_beds,
        all_pairs,
        all_plants,
        find_plant,
        plant_of,
        plantings_in,
        room_left,
    }
    garden ++> main {
        NoSuchName,
        Refused,
        all_beds,
        add_bed,
        add_pair,
        add_plant,
        bed_of,
        check_date,
        find_bed,
        find_plant,
        open_garden,
        plant_in,
        plant_of,
        remove_bed,
        save_garden,
        unplant,
        water,
    }
    questions ++> views { needs_water, ready_to_harvest, what_fits, removal_affects }
    views ++> main {
        describe_beds,
        describe_plants,
        describe_pairs,
        describe_water,
        describe_harvest,
        describe_fits,
        describe_affected,
    }
    garden ++> assistant {
        NoSuchName,
        Refused,
        add_bed,
        add_pair,
        add_plant,
        check_date,
        conflicts,
        find_bed,
        find_plant,
        plant_in,
        remove_bed,
        room_left,
        save_garden,
        unplant,
        water,
    }
    views ++> assistant {
        describe_beds,
        describe_plants,
        describe_pairs,
        describe_water,
        describe_harvest,
        describe_fits,
        describe_affected,
    }
    assistant ++> main { chat }
    include garden ++> questions { seed_garden, add_bed, plant_in, water }
    include garden ++> assistant { open_garden, plantings_in }
    include garden ++> main { plantings_in }
}
