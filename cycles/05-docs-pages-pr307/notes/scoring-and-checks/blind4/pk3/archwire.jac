graph layers {
    garden | questions | show | assistant | main;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> show {
        Planting,
        beds,
        plants,
        plantings,
        plantings_in,
        plant_of,
        bed_of,
        room_left,
        pairs,
        find_plant,
        find_bed,
        find_planting,
        next_water,
        harvest_day,
    }
    garden ++> questions {
        Planting,
        Plant,
        Grows,
        Helps,
        plantings,
        plantings_in,
        plants,
        plant_of,
        bed_of,
        room_left,
        find_bed,
        find_plant,
        find_planting,
        clashes,
        helps,
        next_water,
        harvest_day,
    }
    questions ++> show { needs_water, ready_to_harvest, advise, affected_by }
    garden ++> main {
        UnknownName,
        Refused,
        set_today,
        load,
        save,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        put_in,
        take_out,
        water,
        plantings,
        plantings_in,
        find_bed,
        today,
    }
    garden ++> assistant {
        today,
        find_bed,
        find_plant,
        clashes,
        put_in,
        save,
        add_bed,
        add_plant,
        add_pair,
        take_out,
        remove_bed,
        plantings_in,
        water,
    }
    show ++> assistant {
        show_beds,
        show_plants,
        show_pairs,
        show_plantings,
        show_water,
        show_harvest,
        show_advice,
        show_affected,
        planting_line,
    }
    assistant ++> main { chat_loop }
    show ++> main {
        planting_line,
        show_beds,
        show_plants,
        show_pairs,
        show_plantings,
        show_water,
        show_harvest,
        show_advice,
        show_affected,
    }
    include garden ++> questions { UnknownName, seed, add_bed, add_plant, add_pair, put_in, water }
    include garden ++> assistant { UnknownName, seed, plantings_in, find_planting, set_today }
}
