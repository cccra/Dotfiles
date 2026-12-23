// Loads colors.css again when it changes, so that `theme` recolours Spotify
// while it is running. `spicetify refresh` writes the file.
(() => {
  const root = document.documentElement;
  const style = document.createElement("style");
  let loaded = "";

  // Sets --palette-scheme for user.css, by the brightness of the background.
  function setScheme() {
    const rgb = getComputedStyle(root).getPropertyValue("--spice-rgb-main");
    const [r, g, b] = rgb.split(",").map(Number);
    const light = 0.299 * r + 0.587 * g + 0.114 * b > 128;
    root.style.setProperty("--palette-scheme", light ? "light" : "dark");
  }

  async function update() {
    try {
      const reply = await fetch("/colors.css", { cache: "no-store" });
      const css = await reply.text();
      // The file is briefly empty while it is being written.
      if (!reply.ok || css === loaded || !css.trimEnd().endsWith("}")) return;
      loaded = css;
      style.textContent = css;
      // Before user.css, which sets some of the same variables.
      const user = document.querySelector('link[href^="user.css"]');
      if (user) user.before(style);
      else document.head.append(style);
      setScheme();
    } catch {
      // Tried again at the next tick.
    }
  }

  update();
  setInterval(update, 1000);
})();
