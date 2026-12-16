graph layers {
    main | assistant | display | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> main {
        Garden,
        WrongName,
        BadValue,
        Refused,
        Clash,
        load_garden,
        save_garden,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
        plant,
        unplant,
        mark_watered,
        list_beds,
        list_plants,
        list_pairs,
    }
    garden ++> questions {
        Garden,
        Bed,
        Plant,
        Planting,
        PlantingView,
        Helps,
        Holds,
        plant_of,
        bed_of,
        check_date,
        find_bed,
        find_plant,
        harmed_neighbours,
        used,
        view,
    }
    include garden ++> questions {
        BUILT_IN_PLANTS,
        WrongName,
        new_garden,
        add_bed,
        plant,
        mark_watered,
    }
    garden ++> display { BedView, PlantView, PairView, PlantingView }
    questions ++> main { needs_water, ready_to_harvest, what_fits, affected_by }
    questions ++> display { WaterDue, HarvestDue, BedFit }
    display ++> main {
        show_beds,
        show_plants,
        show_pairs,
        show_water,
        show_harvest,
        show_fit,
        show_affected,
    }
    assistant ++> main { chat }
    garden ++> assistant {
        Garden,
        GardenError,
        Clash,
        BedView,
        PlantView,
        PairView,
        PlantingView,
        load_garden,
        save_garden,
        list_beds,
        list_plants,
        list_pairs,
        plant,
        unplant,
        mark_watered,
        add_bed,
        remove_bed,
        add_plant,
        add_pair,
    }
    include garden ++> assistant { WrongName }
    questions ++> assistant {
        WaterDue,
        HarvestDue,
        BedFit,
        needs_water,
        ready_to_harvest,
        what_fits,
        affected_by,
    }
}
