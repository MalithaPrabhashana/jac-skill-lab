graph layers {
    main | assistant | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> main {
        open_garden,
        keep,
        beds,
        plants,
        plantings_in,
        plant_of,
        free,
        describe,
        find_plant,
        make_bed,
        drop_bed,
        make_plant,
        relate,
        put,
        pull,
        water_bed,
        BadDate,
        UnknownName,
        Refused,
        find_bed,
        Helps,
        Harms,
    }
    garden ++> questions {
        Planting,
        plant_of,
        bed_of,
        plantings_in,
        all_plantings,
        plants,
        find_bed,
        find_plant,
        free,
        helps,
        harms,
        clashes_with,
        check_day,
        day_after,
        UnknownName,
    }
    questions ++> main {
        needs_water,
        ready_to_harvest,
        water_due,
        harvest_due,
        fits_in,
        companions_of,
        affected_by,
    }
    garden ++> assistant {
        beds,
        plants,
        plantings_in,
        plant_of,
        free,
        describe,
        find_bed,
        make_bed,
        drop_bed,
        make_plant,
        relate,
        put,
        pull,
        water_bed,
        keep,
        today,
        find_plant,
        Harmful,
    }
    questions ++> assistant {
        Companions,
        BedFit,
        companions_of,
        needs_water,
        ready_to_harvest,
        water_due,
        harvest_due,
        fits_in,
        affected_by,
    }
    assistant ++> main { chat }
    include garden ++> assistant { open_garden, UnknownName }
    include garden ++> questions { open_garden, make_bed, put, water_bed }
}
