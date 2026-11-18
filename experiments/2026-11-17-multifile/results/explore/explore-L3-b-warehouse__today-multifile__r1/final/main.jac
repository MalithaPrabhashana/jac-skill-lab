import from data.seed { seed_warehouse }
import from walkers.audit { Audit }
import from walkers.restock { Restock }
import from util.fmt { format_report }

with entry:__main__ {
    warehouse = seed_warehouse();

    audit = warehouse spawn Audit();
    print(format_report("Low stock before restock:", audit.low_products));

    restock = warehouse spawn Restock();
    print(f"Restocked {restock.changed} product(s).");

    audit_after = warehouse spawn Audit();
    print(format_report("Low stock after restock:", audit_after.low_products));
}
