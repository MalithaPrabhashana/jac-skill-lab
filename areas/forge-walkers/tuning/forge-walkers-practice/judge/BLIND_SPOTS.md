# What this test cannot catch

Fakes the judge passed that a user using links and buttons could not notice (forge reviewer):

- fake-feature: FAKE.md (judge/known-bad/fake-feature/FAKE.md:4-7) and store.jac (judge/known-bad/fake-feature/store.jac:102-166) show the walker (`walker`/`spawn`/`visit`) replaced by a plain `while frontier` Dijkstra function with byte-identical stops/order/distance output; the only difference is the absence of the walker idiom in store.jac, which no click or link in the running app can ever reveal, so this is a blind spot of browser testing, not a missing checklist item.
