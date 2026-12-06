# What this test cannot catch

Fakes the judge passed that a user using links and buttons could not notice (forge reviewer):

- fake-feature-2: faster than the judge: the fake's setInterval resyncs the displayed score every 400ms (judge/known-bad/fake-feature-2/pages/(auth)/scoreboard/index.jac:9-11), well inside the judge's 1-3s per browser step, so by the time the judge ever looks at the card again the stale read has already healed and no checklist item can catch it
