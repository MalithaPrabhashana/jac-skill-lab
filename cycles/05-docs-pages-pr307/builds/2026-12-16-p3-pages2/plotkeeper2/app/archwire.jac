graph layers {
    garden | store | questions | show | assistant | main;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> store {
        WrongName,
        Plant,
        Bed,
        Planting,
        Helps,
        Harms,
        Holds,
        Of,
        plants,
        beds,
        plantings_in,
        plant_of,
        find_plant,
        seed_builtins,
        clear_garden,
    }
    garden ++> show {
        Plant,
        Planting,
        Helps,
        Harms,
        beds,
        plants,
        plantings_in,
        plant_of,
        bed_of,
        used,
        find_plant,
        find_bed,
        today_iso,
        due_on,
    }
    garden ++> main {
        WrongName,
        Refused,
        Harmful,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        plant_in,
        unplant,
        water,
        plant_of,
        bed_of,
        set_today,
    }
    store ++> main { BadFile, GARDEN_FILE, load, save }
    store ++> assistant { GARDEN_FILE, save }
    garden ++> assistant {
        Harmful,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        plant_in,
        unplant,
        water,
        plant_of,
        bed_of,
        today_iso,
    }
    show ++> assistant {
        show_beds,
        show_plants,
        show_pairs,
        show_water,
        show_harvest,
        show_fits,
        show_affected,
    }
    assistant ++> main { chat }
    show ++> main {
        show_beds,
        show_plants,
        show_pairs,
        show_water,
        show_harvest,
        show_fits,
        show_affected,
    }
    garden ++> questions {
        WrongName,
        Plant,
        Planting,
        Helps,
        beds,
        plants,
        plantings_in,
        plant_of,
        bed_of,
        find_bed,
        find_plant,
        used,
        helps,
        conflicts,
        today_iso,
        due_on,
    }
    questions ++> show { needs_water, ready_to_harvest, what_fits, removing }

    include garden ++> main { find_bed, find_plant, helps, plantings_in, used }
    include store ++> assistant { load }
    include garden ++> assistant {
        WrongName,
        beds,
        find_bed,
        find_plant,
        helps,
        plantings_in,
        seed_builtins,
        set_today,
        plant_in,
        add_bed,
    }
    include garden ++> store {
        BUILTIN_PLANTS,
        add_bed,
        add_pair,
        add_plant,
        find_bed,
        harms,
        plant_in,
        water,
    }
    include garden ++> questions { add_bed, plant_in, seed_builtins, set_today, water }
}
