graph layers {
    main | cli | assistant | questions | views | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    cli ++> main { run }
    assistant ++> cli { chat }
    questions ++> assistant { show_water, show_harvest, show_fits, show_affected }
    views ++> assistant { show_beds, show_bed, show_plants, show_companions, plural }
    garden ++> assistant {
        today_iso,
        save_garden,
        add_bed,
        find_bed,
        remove_bed,
        add_plant,
        add_pair,
        find_plant,
        clashes,
        plant_in,
        unplant,
        record_watering,
    }
    views ++> cli { show_beds, show_bed, plural, show_plants, show_companions }
    garden ++> cli {
        NotFound,
        Refused,
        open_garden,
        save_garden,
        add_bed,
        find_bed,
        remove_bed,
        add_plant,
        add_pair,
        find_plant,
        clashes,
        plant_in,
        unplant,
        record_watering,
    }
    questions ++> cli { show_water, show_harvest, show_fits, show_affected }
    views ++> questions { plural }
    garden ++> questions {
        Planting,
        Helps,
        NotFound,
        parse_day,
        day_or_today,
        plantings,
        plant_of,
        bed_of,
        plantings_in,
        find_bed,
        find_plant,
        plants,
        beds,
        used,
        clashes,
        helps,
    }
    garden ++> views {
        Bed,
        Planting,
        Helps,
        Harms,
        beds,
        plants,
        plant_of,
        plantings_in,
        used,
        find_bed,
        find_plant,
    }
    include garden ++> questions { seed, add_bed, add_plant, add_pair, plant_in, record_watering }
    include garden ++> cli { beds, plantings, plantings_in, plant_of }
    include garden ++> assistant { NotFound, open_garden, clear, garden_path }
}
