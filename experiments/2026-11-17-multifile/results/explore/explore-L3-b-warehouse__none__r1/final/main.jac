import from data.seed { build_warehouse }
import from walkers.audit { Audit }
import from walkers.restock { Restock }
import from util.fmt { fmt_report }

with entry {
    warehouse = build_warehouse();

    audit = Audit();
    warehouse spawn audit;
    print(fmt_report("Low stock", audit.low));

    restock = Restock();
    warehouse spawn restock;
    print(f"Restocked {restock.changed} product(s)");

    recheck = Audit();
    warehouse spawn recheck;
    print(fmt_report("Low stock after restock", recheck.low));
}
