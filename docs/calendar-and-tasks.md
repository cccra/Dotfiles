# Calendar and tasks

[← README](../README.md)

![The calendar panel](images/calendar.jpg)

## Calendar

The calendar panel shows Nextcloud calendars. vdirsyncer syncs them to
`~/.local/share/calendars` every 15 minutes and khal reads them.

Click a day to list its events, and again for what is coming up. Click an event to see all of it:
its whole title, how long it takes, how it repeats, the place, who is in it, and the description
with links that open. A call has a button to join it. Another click closes it. An event picked in
the launcher, or the next one on the bar, opens the panel with its details already showing.

To set it up:

1. Create an app password in Nextcloud (Settings → Security → Devices & sessions).
2. Store it in the keyring:
   `secret-tool store --label="Nextcloud (vdirsyncer)" service vdirsyncer user gus`
3. First sync, then enable the timer:
   ```sh
   vdirsyncer discover && vdirsyncer metasync && vdirsyncer sync
   systemctl --user enable --now vdirsyncer.timer
   ```

The server address and username are in `.config/vdirsyncer/config`. Calendars
hidden from the eye button in the panel are listed in
`.config/khal/hidden-calendars`.

## Tasks

![The tasks panel](images/tasks.jpg)

Super + Shift + T, or the tick on the bar, opens the tasks panel
(`panels/TasksPanel.qml`) with Nextcloud's Inbox, Next, Later, Waiting, Scheduled and Someday
lists. Later holds what is committed to but not ready to start. The number on the bar
counts the tasks due today or before.

These lists are for work. The Personal list is apart from them, behind the last button at the
top: its tasks are left out of the contexts, the projects, the number on the bar and the
launcher, which finds them with `!p`. The panel opens on the work lists each time.

- The buttons at the top, or <kbd>Ctrl</kbd> + <kbd>Tab</kbd>, show the tasks by list, by
  context or by project, or the personal ones. Tags that start with @ are contexts and the
  others are projects. A context or project has its tasks from every list, grouped by list.
- <kbd>Tab</kbd> goes to the next list, context or project. Click a tag below the field
  to filter by it.
- <kbd>Ctrl</kbd> + <kbd>F</kbd>, or the magnifier at the top, searches the titles, numbers,
  tags and notes in every list at once, whatever was shown. Work and personal tasks stay apart:
  a switch shows how many each has, and <kbd>Tab</kbd> goes from one to the other.
  <kbd>Return</kbd> selects the first task found, and <kbd>Esc</kbd> goes back to what was shown.
- Type and press <kbd>Return</kbd> to add a task to the list shown, or to Next from a
  context or project. It gets that context or project as a tag, as well as the tags in
  use as filters and any words that start with @. It appears at the top, right below the
  field, and is selected, so <kbd>Ctrl</kbd> + <kbd>Return</kbd> or its pencil adds the
  details. <kbd>Ctrl</kbd> + <kbd>Return</kbd> while typing opens them before it is added.
- New tasks are numbered: T332 for work, P003 in the personal list. A number stays with its
  task in any list.
- Click a task to select it, which shows its whole title and notes. The pencil on it, or on the
  task under the pointer, changes its title, list, tags, priority, date, time and notes, or
  deletes it. So do a right click and, for the selected task, <kbd>Ctrl</kbd> +
  <kbd>Return</kbd>. In there <kbd>Ctrl</kbd> + <kbd>Return</kbd> saves,
  and <kbd>Esc</kbd> goes back. Changes that are not saved stay there when the panel closes.
- <kbd>Ctrl</kbd> + click chooses several tasks, and <kbd>Ctrl</kbd> + <kbd>A</kbd> all those
  shown. The buttons at the top then change or complete them together.
- Click a circle to complete a task, and again to undo that until the panel closes.
  Nothing else moves while the panel is open: ticked tasks stay where they are, and ones that
  come in from elsewhere are last. The next time it opens, the tasks are in order again.
  A task that repeats has to be completed in Thunderbird or Nextcloud.

vdirsyncer keeps the lists in `~/.local/share/tasks`, with the same password and timer as
the calendars. The `tasks` script, which needs `python-icalendar`, reads and changes them:
`tasks` prints the open ones for work, `tasks personal` prints the others, and
`tasks add personal "Buy milk" @Out` adds one. `tasks help` lists the rest. If a task gets a
number that was given to another one elsewhere before the sync, `tasks sync` gives it the
next. If a task was changed both here and on the server between syncs, the server's version
stays.

The daily stand-up page, installed as an app from Claude desktop with full access, runs the
script too. It syncs when it opens and shows the work tasks with their numbers. Changes made to
the page in a browser or on a phone wait until the app is open.

To set up the tasks, after the calendars:

```sh
vdirsyncer discover nextcloud_tasks && tasks sync
```

To add a list, add it to `collections` in `.config/vdirsyncer/config` and to `lists` in
`services/Tasks.qml`, and run `discover` again: until then the timer syncs nothing, not even
the calendars. If a list is emptied on the server, vdirsyncer refuses to empty it here: run
`vdirsyncer sync --force-delete nextcloud_tasks/inbox`.

Super + T, or the arrow at the top of the panel, goes to Planify (`planify`), which
has the rest. Connect it to Nextcloud in its own settings, under Accounts.

## Calendar window

Super + C, or the arrow at the top of the calendar panel, opens Thunderbird's
calendar in a window of its own, or goes to it. Thunderbird cannot do this itself, so it
needs the small add-on in `.config/thunderbird-windows`:

1. Run `thunderbird-window pack ~/thunderbird-windows.xpi`.
2. In Thunderbird, open Add-ons and Themes, choose Install Add-on From File in the
   cogwheel menu, and pick that file.

Thunderbird syncs with Nextcloud by itself: add the calendars there with New Calendar →
On the Network. The window has the class `thunderbird-calendar`. `thunderbird-window tasks`
opens Thunderbird's tasks in the same way, with the class `thunderbird-tasks`.
