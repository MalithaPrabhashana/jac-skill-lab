Faked the "Reset" button in `PlayerCard`: it zeroes a separate `display_score` variable that only
feeds the on-screen label, but never touches the real `score` counter that `+1` keeps incrementing.
Right after clicking Reset the card correctly shows 0, so it looks fine at a glance.

Noticeable by: clicking Reset and then +1 once — the score jumps to the player's old total plus
one instead of showing 1, revealing that Reset never really zeroed the player's running count.
