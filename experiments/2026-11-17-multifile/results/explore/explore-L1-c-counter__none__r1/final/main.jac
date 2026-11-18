import stats;
import report;

with entry {
    stats.record("/home");
    stats.record("/home");
    stats.record("/about");

    print(f"total: {stats.total()}");
    print(f"/home: {stats.count_for('/home')}");
    print(f"/about: {stats.count_for('/about')}");
    print(`report.summary());

    stats.reset();

    print(f"after reset -> total: {stats.total()}");
    print(f"after reset -> /home: {stats.count_for('/home')}");
    print(`report.summary());
}
