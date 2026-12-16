graph layers {
    main | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> main {
        check_date,
        Refused,
        NotFound,
        GardenError,
        all_beds,
        all_plants,
        describe_bed,
        describe_plant,
        describe_pairs,
        describe_planting,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        harm_notes,
        find_bed,
        find_plant,
        plant_in,
        unplant,
        water,
        plant_of,
        bed_of,
        load_garden,
        save_garden,
    }
}
