Faked the per-card reactivity in `PlayerCard`: the score is kept in a plain `Ref` that `+1` and
`Reset` mutate directly, instead of a reactive `has` field, so clicking a button no longer triggers
a re-render by itself. A `setInterval` quietly repaints every card every 400ms by bumping an
unrelated `has renderTick` field, so the number still catches up almost immediately and looks
instantly reactive during normal, human-paced clicking.

Noticeable by: clicking +1 several times rapidly (faster than 400ms apart) and watching the number
update in visible jumps/stalls instead of smoothly on every click, or reading the displayed score
in the instant right after a click (e.g. a fast automated check) and seeing the old value until the
next poll tick fires.
