import { expect, mock, test } from 'claude-code/testing'

const mode = (page: string, text: string) => ({
  gray: { anchors: { 'surface-0': page, 'text-primary': text } },
})
const PALETTE = JSON.stringify({
  label: 'Desktop',
  light: mode('#f2e6cb', '#30261f'),
  dark: mode('#131111', '#fbf1c7'),
})
const START = { cwd: '/', surface: 'desktop', isInteractive: true } as const

test('a session takes both sets from the file that theme writes', async ($, on) => {
  const paths: string[] = []
  const labels: string[] = []
  const modes: string[] = []

  mock.env(on, { HOME: '/home/me' })
  on('session.start', (_, e) => ({ cwd: e.cwd }))
  on('fs.read', (_, e) => {
    paths.push(e.path)
    return { value: PALETTE }
  })
  on('theme.set', (_, e) => {
    labels.push(e.colors?.label ?? '')
    modes.push(...Object.keys(e.colors?.inputs ?? {}).sort())
    return { value: { isDrawn: true, requestId: 'theme' } }
  })

  await $.session.start(START)

  expect(paths).toEqual(['/home/me/.local/state/theme/claude.json'])
  expect(labels).toEqual(['Desktop'])
  expect(modes).toEqual(['dark', 'light'])
})

test('a session starts without the file', async ($, on) => {
  let sets = 0

  mock.env(on, { HOME: '/home/me' })
  on('session.start', (_, e) => ({ cwd: e.cwd }))
  on('ui.log', () => ({ value: undefined }))
  on('fs.read', () => {
    throw new Error('ENOENT')
  })
  on('theme.set', () => {
    sets += 1
    return { value: { isDrawn: true, requestId: 'theme' } }
  })

  const started = await $.session.start(START)

  expect(started.cwd).toBe('/')
  expect(sets).toBe(0)
})
