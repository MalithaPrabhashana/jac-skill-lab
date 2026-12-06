---
name: jac-js-interop
description: Load when a Jac web app page needs a live countdown, timer, stopwatch, polling loop, or anything else driven by setInterval/setTimeout or another browser API that must keep ticking and redraw on its own without a page refresh.
---

# JS browser APIs in a Jac web app client (jac 0.39)

Browser globals (`setInterval`, `clearInterval`, `setTimeout`, `clearTimeout`, `Date`, `console`,
`window`, `localStorage`) are used directly in client code, no import.

## Make every tick redraw the page

Reassigning a plain reactive `has` field inside an interval callback already re-renders the page;
do not also wrap the ticking value in `Ref`:

```jac
def:pub Timer(total: int) -> JsxElement {
    has remaining: int = 0,
        running: bool = False,
        finished: bool = False,
        timer_id: float | None = None;

    def start {
        if running { return; }
        if timer_id is not None { clearInterval(timer_id); }
        running = True;
        finished = False;
        remaining = total;                       # reset before the first tick, not only at zero
        timer_id = setInterval(lambda { tick(); }, 1000);
    }

    def tick {
        remaining = remaining - 1;
        if remaining <= 0 {
            remaining = 0;
            running = False;
            finished = True;
            if timer_id is not None { clearInterval(timer_id); }
        }
    }

    status: str = "Done!" if finished else (f"{remaining}s left" if running else "Not started");
    <div>{status}<button onClick={lambda { start(); }}>Start</button></div>
}
```

- Write `remaining: int = 0;` and reassign it, not `remainingRef: Ref[int] = Ref(0)` and only touch
  `.current`. Mutating a `Ref`'s `.current` does not redraw the page, so a countdown held in a `Ref`
  sits frozen on screen (ticking internally, invisible) until something else happens to re-render.
  If a value must live in a `Ref` for some other reason, also bump a plain field once per tick
  (e.g. `renderTick = Date.now();`) or the number on screen never changes.
- `setInterval`/`setTimeout` return a `float` handle in Jac, not an `int`: type the field that
  stores it `float | None` (`int | None` fails `jac check` with "Cannot assign float to
  int | NoneType").
- In `start`, clear any previous handle and reset the displayed value and any "finished"/"done"
  flag back to the starting value *before* calling `setInterval` again. Resetting only inside
  `tick` when it reaches zero means a value stuck at zero/done from a finished run is never
  restored, so restarting after it finishes looks like it's doing nothing (stays on "Done!").
- Guard `start` with a `running` check and clear the old handle before making a new one; otherwise
  a second call creates a second interval ticking the same field, so it counts down twice as fast.

## One timer per item, not one shared timer for a list

Give each independently-running item (each row of a list, e.g. one countdown per to-do or
workout) its own component instance with its own `has` fields for its handle/remaining/running:

```jac
{[<Timer total={w.seconds} key={w.id} /> for w in workouts]}
```

Do not hoist the handle/remaining/active-id into the parent list component keyed by the item's id
(one `timerRef`, `remainingRef`, `active_id` shared across all rows). Starting a second item then
overwrites the first item's handle and remaining value, so the first item's row stops updating or
jumps to the second item's time; two items can never run independently that way.
