import type { Register } from 'claude-code'

// Copied from Claude Code's plugin-authoring skill, and left as it is.
import { makeColors } from './make-colors.js'

// Paints a session in the colours that `theme` writes. They hold the light and the
// dark set, and the app shows the one for the desktop's colour scheme.
export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const home = await $.env.get('HOME')

    try {
      const palette = await $.fs.read(`${home}/.local/state/theme/claude.json`)
      const { theme, problems } = makeColors(JSON.parse(palette))
      // The app ignores a theme whose text is too faint, and says nothing.
      const unpainted = problems.find(line => line.startsWith("Desktop won't paint"))

      if (unpainted !== undefined) {
        $.ui.toast(unpainted)
      }
      await $.theme.set({ colors: theme })
    } catch (error) {
      $.ui.log(`desktop-theme: ${String(error)}`)
    }

    return next(e)
  })
}
