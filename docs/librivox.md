# Recording for LibriVox

[← README](../README.md)

"Record for LibriVox" in the launcher, or `librivox` in a terminal, opens a reader that scrolls
while you speak, with the recorder behind it (`scripts/.local/bin/librivox` and
`.config/librivox/index.html`).

1. **The text**: paste the first post of the project on the LibriVox forum, a link to the text,
   or the words themselves. To go on with the last recording, click it below. What is on the clipboard is filled in already. The forum shows its
   posts only to members, so a link to a post does not work.
   To skip the copying, drag "Record this" from "Getting started", which has the one-minute test too, to the bookmarks of the browser, once: a
   click on it in the forum opens the first post in the reader, through a `librivox:` link.
   For a weekly or fortnightly poem, use the first post: it has the poem in it, which you can
   trim before you read, and the file is named with your initials.
   For a short story, paste its link. One into a magazine at Project Gutenberg opens that story.
   One to a scan at the Internet Archive opens the words that a machine read there, beside the
   pages, to be corrected before you read. A whole list, with lines such as
   `Title - Author | 2,165 wc https://...`, is kept as "Stories to read", which you can search and
   filter by length.
2. **The section**: pick the chapter. The Magic Window of the project says which
   parts make up a section, such as "Sonnets 11-20", and which are unclaimed. When the page asks
   for it, paste its rows, and the section number then picks the parts. The words to read before and after it, the file name and the
   silences come from the post, or else are the usual ones. Check them against the post.
   For **the whole book**, as a project of your own, choose that above the parts. Each becomes a
   section: point at one to leave it out or to read it with the one before. What comes before and
   after the text, such as the contents, is left out already. The book then has a page with all its
   sections, how far each is and the next one to record, and it stays under "Go on with". It also says
   how to offer the book on the forum. Once your project has a first post, paste it under "Change
   the plan", and the sections that you begin after that follow it.
3. **The sound check**: three quiet seconds and a few lines of reading. It says how far to turn the
   gain, and how noisy the room is.
4. **Reading**: <kbd>Space</kbd> records and pauses. The text moves at your pace while you speak,
   waits while you don't, and learns your pace when you scroll it. After a slip,
   <kbd>Backspace</kbd> goes back to the last gap between words, plays about 3 seconds up to it and
   records on from there. What you have read is faded, and as the recording plays it fills with
   colour, word by word, up to where the text is at full strength: that is where you begin. The last
   three seconds are counted down, and then "Speak" and a red mark say that it is your turn. Press it again while it plays to go back to the pause before,
   with about 8 seconds to listen to. To know the exact word, the computer voice of `espeak-ng` says
   the last lines to itself and the recording is held against that. Without it the place is guessed
   from your pauses, and can be some words off.
   You need not hit "Speak" exactly. The microphone is on a little before it, and the new recording is cut in
   where you begin, with the gap before it as long as it was. Reading along with the playback is fine.
   **Going on**, after a pause or on another day, begins in the same way: the last audio plays, and you
   read on where it ends, also when you have scrolled elsewhere in between. After a short pause that is
   3 seconds, otherwise 8. To go on from another place, click it. In text that has audio, choose "Read from
   here": that starts at once, after the pause before that word, and asks first if more than a few seconds of audio would go.
   Further on, it asks whether to leave out the words between.
   **What has audio** is faded, and a thin line runs beside it, left by the mark. What is still to be
   recorded is at full strength, without a line, and so is anything that you left out.
   **The key or button that stops the reading** is heard by a microphone that is close to it, so that sound is
   left out at the end of the audio.
   **Pauses that belong in the text** are counted down in the same way: before you begin, after the
   title, between parts and scenes, before the last words, and the silence at the end. It counts from
   when you stop speaking, and lets go as soon as you speak. How long they are comes from the first post,
   where it says so, and can be changed under Details. Otherwise it is 2.5 seconds after a title and between
   parts, as audiobook narrators do, and there is no timer between paragraphs or verses unless you set one.
   To record **one line in the middle** over, pause, click it and choose "Record this line again".
   It plays what it found. Drag its ends, or use <kbd>←</kbd> and <kbd>→</kbd>, with
   <kbd>Shift</kbd> for the end, if they are off. Then read the line, and hear it between its neighbours.
   <kbd>Space</kbd> pauses, and a click in the waveform plays from there. It counts once you choose "Use it", and until then the old one stays.
   To **listen back**, press <kbd>L</kbd> or Listen, or click a line and choose "Listen from here". It plays from
   the mark, on the same page, and the text follows. <kbd>Space</kbd> pauses it, and then you can record or listen on.
   To jump, click a line, or the bar above the buttons, or use <kbd>←</kbd> and <kbd>→</kbd> for 5 seconds.
   Where something sounds wrong, Retake or <kbd>Backspace</kbd> takes that sentence to record it again, also after a
   pause or when you have scrolled to it. What comes after it stays. <kbd>M</kbd> only marks it and plays on.
   "3 marks" then goes through them one after the other.
   Beside the time is how much is left, at the pace of the recording so far. While you read, only
   the text, the time and the button are there. Move the mouse for the rest. The three dots have the pace,
   the size of the text, the characters, the hard words, the sound check and the keys.
   **Hard words** lists old, rare and foreign words and names, and comes up once before you start.
   How they are said comes from Wiktionary, which is sent the words. A note that you add
   shows above the word in the text, in every section of the book.
   **Color the characters** gives the lines of each one a color. It is off until you turn it on. At
   the top are only those who speak around the passage you are in, always in the same order. That
   changes as seldom as it can, mostly between scenes, and the three dots have the whole cast. Who speaks is a
   guess: click a line to put it right, for that paragraph or for all lines of the character.
   **Edit the characters**, in the three dots or with a click on a name at the top, is where you rename, add and delete them for the whole book, and give them another color.
   The eight colors have enough contrast to read, and differ with every kind of color blindness, in light and in dark. Open one to
   see all its lines, in every section that you have begun. A
   name that is taken joins the two, and every change can be undone until you close the recorder.
5. **Finish** cleans the sound up, cuts the ends, sets the volume and writes an MP3 as LibriVox
   wants it: 44.1 kHz, mono, 128 kbps constant, 89 dB, without tags. Then it holds the file
   against those rules.

**Cleaning up** repairs clipped peaks, cuts what is below 80 Hz, takes out the hum of the mains
and some of the hiss, and evens out the volume. Light takes 6 dB off the hiss and Strong takes 12.
Compare it with how it was recorded before you choose. **Edit** opens the WAV in Tenacity:
export over the same file, and "Use my edits" makes the MP3 again. The one-minute test, for new
readers, is left as it was recorded, because LibriVox asks for that.

A book has a folder in `~/aud/librivox`, with an MP3 and a WAV for each section. Poems
are together in `poems`, short stories in `stories`, and tests in `tests`. The folder
beside them with the same name has everything that was recorded, retakes too, at 10 MB a minute.

**All recordings**, on the first page, has them by book, and there you begin another section of one.
The bin beside a recording, or "Delete recording" in the three dots of the reader, moves it to the
trash after a question: that folder, and the MP3, the WAV and any project of an editor with the same
name. How words are said and who speaks are shared by the sections of a book, so they stay. A book
without recordings can be deleted there too.

On a Zoom H6, choose Menu → USB → Audio Interface → Multi Track, which has 24 bits where Stereo
Mix has 16. Leave its Lo Cut and its compressor off, and aim for peaks of about −12 dB. The
recorder finds the channel with your voice by itself.

`librivox check FILE` holds any recording against the rules, and `librivox export FILE.wav` makes
the MP3 from one that was recorded or edited elsewhere.
