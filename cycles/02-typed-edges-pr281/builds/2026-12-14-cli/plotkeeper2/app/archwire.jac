graph layers {
    main | assistant | keeper | questions | garden;
}

graph spaces {
    space plotkeeper: native { entry main; }

    app plotkeeper { run plotkeeper; }
}

graph import {
    garden ++> keeper { Garden, Plant, Planting, Refused, Relation, parse_day, load_garden }
    garden ++> questions { Garden, Bed, Plant, Planting, Relation }
    questions ++> keeper {
        needs_water,
        ready_to_harvest,
        what_fits,
        affected_by_removing,
        water_due,
        harvest_due,
    }
    keeper ++> main { Keeper, open_keeper }
    keeper ++> assistant { Keeper, open_keeper }
    assistant ++> main { chat }
    garden ++> main { UnknownName, Refused, Clash, parse_day }
}
