/* global ExtensionAPI, Services, ChromeUtils, Components, Ci */

// Opens the calendar or the tasks in a window of their own, for the thunderbird-window
// script. It is a main window with one more tab, as "Move to New Window" makes, and
// hides the bars that lead elsewhere while that tab is shown. The window's class is
// thunderbird-calendar or thunderbird-tasks, for Hyprland's window rules.
//
// A running Thunderbird gets the name on the command line, as `-window NAME`. One that
// is starting reads its command line before add-ons load, so there it comes from the
// environment, in THUNDERBIRD_WINDOW.
const NAMES = ["calendar", "tasks"];
const MARK = "single-tab-window";
const CONTRACT = "@dotfiles/window-command-line;1";
const CID = Components.ID("{6c0f5a5e-3a0b-4d0c-9a58-6d1f7a0b3c11}");
const READY = "browser-delayed-startup-finished";

const nameOf = win => win.document.documentElement.getAttribute(MARK);

function openMain() {
  return Services.ww.openWindow(null, "chrome://messenger/content/messenger.xhtml", "_blank", "chrome,dialog=no,all", null);
}
function open(name) {
  const there = [...Services.wm.getEnumerator("mail:3pane")].find(win => nameOf(win) === name);
  if (there) {
    there.focus();
    return;
  }
  const win = openMain();
  win.arguments = [null, { action: "open", tabs: [{ tabType: name, tabParams: {} }] }];
  win.addEventListener("DOMContentLoaded", () => {
    const root = win.document.documentElement;
    root.setAttribute(MARK, name);
    root.setAttribute("windowclass", `thunderbird-${name}`);
    const style = win.document.createElementNS("http://www.w3.org/1999/xhtml", "style");
    style.textContent = `:root:has(.tabmail-tab[type="${name}"][selected]) {
      --spaces-total-width: 0px !important;
      & :is(#tabs-toolbar, #spacesToolbar, #spacesPinnedButton) { display: none !important; }
    }`;
    root.append(style);
  }, { once: true });
}

const handler = {
  QueryInterface: ChromeUtils.generateQI(["nsICommandLineHandler", "nsIFactory"]),
  createInstance(iid) { return this.QueryInterface(iid); },
  helpInfo: "  -window <name>     Open calendar or tasks in a window of its own.\n",
  handle(cmdLine) {
    const bare = cmdLine.length === 0;
    const name = cmdLine.handleFlagWithParam("window", false);
    if (cmdLine.state === Ci.nsICommandLine.STATE_INITIAL_LAUNCH) return;
    if (NAMES.includes(name)) open(name);
    // Started again, Thunderbird goes to any main window it has. With only these left,
    // it should open the mail.
    else if (bare && [...Services.wm.getEnumerator("mail:3pane")].every(nameOf)) openMain();
    else return;
    cmdLine.preventDefault = true;       // no other window
  },
};

const starting = {
  observe() {
    this.stop();
    open(this.name);
  },
  start(name) {
    this.name = name;
    if (Services.wm.getMostRecentWindow("mail:3pane")?.gMailInit?.delayedStartupFinished) open(name);
    else Services.obs.addObserver(this, READY);
  },
  stop() {
    try { Services.obs.removeObserver(this, READY); } catch {}   // it was not waiting
  },
};

this.singleTabWindows = class extends ExtensionAPI {
  onStartup() {
    Components.manager.QueryInterface(Ci.nsIComponentRegistrar).registerFactory(CID, "Window command line", CONTRACT, handler);
    Services.catMan.addCategoryEntry("command-line-handler", "e-dotfiles-window", CONTRACT, false, true);
    const name = Services.env.get("THUNDERBIRD_WINDOW");
    Services.env.set("THUNDERBIRD_WINDOW", "");      // only once
    if (NAMES.includes(name)) starting.start(name);
  }
  onShutdown() {
    starting.stop();
    Services.catMan.deleteCategoryEntry("command-line-handler", "e-dotfiles-window", false);
    Components.manager.QueryInterface(Ci.nsIComponentRegistrar).unregisterFactory(CID, handler);
  }
  getAPI() { return {}; }
};
