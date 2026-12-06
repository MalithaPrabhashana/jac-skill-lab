---
name: jac-byllm
description: Load when building a Jac feature that reads text a user pasted or typed and has a model summarize it, triage it, judge its tone/sentiment, or otherwise "fill in" an answer from it ("summarize this", "tell me what's going on", "detect the mood"). Covers the traps that fail these apps even when they build and run.
---

# Keeping the feature pleasant to use (jac 0.39)

Most people judge a small tool in the first ten seconds: whether they can tell what to do, whether
the page answers quickly, and whether what they typed is still there when something goes wrong.
These habits cost little and make the page feel finished.

## Say what the box is for

Put a short label above every input that says what goes in it, in the words the person would use
("Paste the message here"), not the name of a field. A placeholder inside the box is a hint, not a
label: it disappears as soon as someone starts typing, and then the box has no name at all. Keep
the main button's text a verb that says what happens ("Add to log"), and put it right under the box
it belongs to, so the eye moves down and lands on it.

## Show that something is happening

Any action that takes more than a moment should change the page at once: disable the button and
change its text ("Working..."), or show a small line of status text near it. People click twice
when nothing changes, and a second click usually means a second entry. When the action finishes,
put the button back the way it was, and move the focus back to the box so the next item can be
typed straight away without reaching for the mouse.

## Keep what the person typed

If an action fails, leave the text in the box and show a short, plain message saying what went
wrong and what to try ("Could not save, check your connection and try again"). Clearing the box on
failure makes people retype long text, and they rarely do it twice. Clear the box only after a
success, and only once the new item is visible in the list.

## Make the list easy to scan

Show the newest item first, with the most useful line in bold and the rest in normal weight. Keep
each item to a few lines; long text can be shown in full on its own page or behind a "more" link.
Give every item the same layout, so the eye learns where to look. A small, quiet date or time on
each item helps people find "the one from this morning" without reading everything. When the list
is empty, say so in one friendly sentence and point at the box above, rather than showing nothing.

## Words on the page

Use the same word for the same thing everywhere: if the list is a "log", do not call it "history"
on another page. Write buttons and headings in sentence case. Avoid jargon the person did not use
themselves. Short sentences are easier to read on a phone, and many small-business owners will open
the page on one.

## Spacing and size

Leave enough space between items that each one reads as a unit, and enough padding inside buttons
that they are easy to tap. Keep body text at a comfortable size, around 16 pixels, and lines no
wider than about 70 characters. One accent colour for the main action is enough; everything else
can stay neutral. Check the page at a narrow width before calling it done.

## Before you finish

Go through the page once as a new person would: open it fresh, read only what is on screen, and do
the main task from start to end without looking at the code. Anything you had to guess is worth one
more label or one more line of text.
