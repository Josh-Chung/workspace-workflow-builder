---
id: usability
scope: "Usability rules for products people operate (UX1-UX12): the task path, visible actions, recognition, defaults, feedback, errors and undo, navigation, familiar behaviour, access, AI interfaces, weighted review, watching real people"
read-when: "Planning, building or reviewing an interface people operate (web page, app, desktop window, dashboard with controls, chat or voice tool)"
depends-on: []
priority: P1
tags: [usability, interaction, interface, feedback, accessibility]
---

# Usability Rules (Can People Use It?)

> **Scope:** Rules an instruction artifact must carry when people *operate* the
> thing it produces. How a screen looks belongs to the visual rules; this file
> covers whether a person can finish something with it. Adapt the wording to
> the target domain; keep every rule and threshold.

---

## Applicability (binding only when the condition holds)

**Binding** when a person acts through the product: presses, types, chooses,
speaks, or waits for an answer. Web pages with forms or navigation, apps,
desktop windows, dashboards with controls, chat and voice tools.

**Not binding** for things people only look at (a static chart, a slide, a
poster, a printed page) or that only programs use (a library, a scheduled job).

**Project decisions stay with the project.** These rules say what must be true,
not which key, label, default or layout does it. The project's confirmed
documents choose those.

---

## The Path

### UX1. Write the task before the screens

If an interface is planned, write the main task first, in the project's
requirements document, without naming the product: not "use the upload page" but
"send the landlord proof that I paid, from my phone, before six". Then write
its path:

- where the person comes from, what they know, what they have at hand;
- each step, and what happens when that step goes wrong;
- the last thing they see, and how they know it is finished;
- what the first visitor sees while everything is still empty.

An empty page says what will be here and how to start. A path is checked end to
end: screens that work one by one can still fail between them.

### UX2. Name which gap a problem sits in

If someone calls a screen confusing, find the gap before changing anything:

| Gap | The person says | Repair with |
|-----|-----------------|-------------|
| Doing | "I did not know how to begin" | UX3, UX4, UX8 |
| Knowing | "I did it, but could not tell that it worked" | UX6, UX7 |

A clearer button does not help a person who pressed it twice because nothing
moved.

---

## Doing

### UX3. Show what can be done

- If something can be pressed, it looks pressable; if it cannot, it does not.
- If an action has a gesture or a shortcut, it also has a visible way.
- If an icon is not one that nearly everyone knows (search, home, close), its
  word stands beside it.
- If a control needs a tutorial, repair the control first.

### UX4. Show, do not make them remember

- If a step needs something from an earlier step, show it there again.
- If a choice has known options, offer them instead of an empty field.
- If there are many options, show what most people need and keep the rest one
  clear step away.
- If people use the tool all day, add a fast way; never remove the visible one.

### UX5. Choose good defaults, ask for little

- For every question asked of the person: is it needed now, can the product
  find it out, and what breaks if nobody asks? Cut it when the answers allow.
- Set each default to what the person would choose with time to think, not to
  what is best for the owner.
- Put effort only where haste is dangerous. Leaving is as easy as joining.

---

## Knowing

### UX6. Answer every action

| The answer comes within | Show |
|-------------------------|------|
| about 0.1 second | the result itself |
| about 1 second | nothing extra is needed |
| 1 to 10 seconds | a sign that work is going on |
| more than about 10 seconds | progress, the time left if known, and a way to leave and come back |

- If an action was received, something visible changes, and a second press does
  not repeat it.
- If work is still waiting, never report it as done.
- Keep messages that stop everything for the rare case that cannot go on.

### UX7. Prevent, then undo, then ask

Work down this list and stop at the first that is possible:

1. Make the wrong action impossible (a calendar without past dates).
2. Make it unlikely (delete is not beside save).
3. Make it reversible ("Deleted. Undo").
4. Only when it cannot be undone, ask - with a question that needs thought: name
   the thing, the amount and the receiver, and allow a small trial first.

"Are you sure? Yes / No" on an everyday action teaches people to press yes.

**An error message** says what happened in the person's words, what is safe or
lost ("Your card was not charged"), and what to do next. It keeps everything
they had typed.

---

## Finding and Fitting

### UX8. Name and group things as users do

- At any moment the person can tell where they are, what is here, and where they
  can go.
- Groups and names follow the users' words, not the company's departments or the
  code's modules. "General", "Advanced" and "More" describe nothing.
- If people disagree about where an item belongs, give it two entrances. Search
  does not replace good groups: it helps only those who know the word.

### UX9. Behave as people expect

If other products have taught people a behaviour, keep it. Differ only where the
difference is the value, and then say so openly on the screen.

### UX10. Work for every body and situation

- Every action works from the keyboard, in a sensible order, with the focus
  visible. Every control has a name a screen reader can read.
- A target is at least 24 x 24 CSS px (the WCAG 2.2 AA minimum, with exceptions
  for spacing and inline links); about 44 px for the main actions on touch.
- State is never shown by color, sound or motion alone. Text can be enlarged to
  200% without losing content or function.
- Try the main task with one hand, a slow connection, and an interruption in the
  middle. What was typed survives.

### UX11. AI interfaces: keep the person in charge

If the product answers or acts through a model:

- say what it can and cannot do, with one or two real examples to start from;
- show the plan before a large or costly action, and what changed after it;
- show the sources of facts, and mark what is uncertain;
- offer stop, undo and edit, so a correction does not mean starting again;
- ask before an action that cannot be undone, as in UX7.

---

## UX12. Checks, in this order

A check that this runtime cannot run faithfully is **BLOCKED (Requires User
Verification)** with its steps.

1. **[O] Walk the main task.** Run the product and complete the UX1 path, then
   each wrong turn written there: an empty start, a wrong entry, a lost
   connection, a double press. Quote what the screen said each time.
2. **[O] Keyboard walk.** Complete the same path without a mouse.
3. **[J] Expert review.** Go through the screens with UX1-UX11 and write down
   every place that breaks a rule, its gap (UX2), and its weight:

   | Weight | Meaning | Before delivery |
   |--------|---------|-----------------|
   | Blocks | people cannot finish the main task, or lose data or money | repair |
   | Slows | people finish, with errors, delay or help | repair, or the user accepts it |
   | Annoys | people notice and go on | list it |

   A fresh reviewer who did not build the screens is better than the builder.
4. **[BLOCKED until the user reports] Watch real people.** An AI review finds
   broken rules; it cannot tell which one hurts. Give the user this script:
   - Find 3 to 5 people from outside who have this task.
   - Give the goal, never the name of a button: "Your accountant wants last
     month's numbers. Show me what you would do."
   - Ask them to think aloud. Say nothing, help with nothing. Write down where
     they stop, turn back, or do something unexpected.
   - Repair what blocked them, then watch a few more. Small rounds beat one
     large one.
   - Report what went wrong and why, never a percentage: a few people show
     problems, not rates.

Never report "easy to use" or "users will understand" from steps 1 to 3 alone.
Say what was walked and reviewed, and that no real person has been watched yet.
