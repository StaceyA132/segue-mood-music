<h1 align="center">Segue</h1>

<p align="center"><strong>From how you feel to how you want to feel, one song at a time.</strong></p>

Type "tired but kind of hopeful" and most mood apps play tired songs. Segue asks where you'd like to end up, then builds a playlist of 8 songs that starts at your mood and moves there in small steps.

<p align="center">
  <a href="docs/demo/demo.mp4"><img src="docs/demo/demo.gif" width="300" alt="Demo: a sad and lonely mood becomes a journey of 8 songs that climbs from blue to gold, then the favorites and the night sky"></a>
</p>

<p align="center"><em>Click the demo for the sharper video. The few seconds the AI takes to think are trimmed.</em></p>

<p align="center">
  <img src="docs/screenshots/ask.png" width="200" alt="The first screen asks how you feel and how you want to feel after 8 songs">
  <img src="docs/screenshots/journey.png" width="200" alt="A journey with a glowing curve, one dot per song, and a vinyl record sliding out of its sleeve">
  <img src="docs/screenshots/sky.png" width="200" alt="A week of moods drawn as a constellation in a night sky">
  <img src="docs/screenshots/favorites.png" width="200" alt="Favorite songs, each with a dot in its mood color">
</p>

*Many of the moods in the night sky are sample data.*

## What it does

- **Say it your way.** Type a feeling, or point to it on a colorful mood map.
- **Choose where to go.** Lift me up, calm me down, or stay here.
- **See the path.** A glowing curve has one dot per song, and the whole screen changes color with the mood.
- **Know why.** Every song has a short reason, like "A little brighter: hopeful and gentle."
- **Change it.** Happier, Calmer and More energy swap the current song and the ones after it.
- **Look back.** Each journey becomes a star in your night sky, and you can play it again.

## How it works

Every mood and every song has a spot on the same map: how pleasant it feels, and how much energy it has.

```
Your words → Safety check → On-device AI → A spot on the map → Journey builder → 8 songs
```

1. **Read the feeling.** Apple's on-device model (Foundation Models) fills in a small form with a few feeling words, pleasantness and energy. On phones without Apple Intelligence, a word list does the job.
2. **Draw the path.** The app draws a line from your mood to where you want to be, with 8 evenly spaced points.
3. **Pick the songs.** For each point, `JourneyBuilder` scores the songs by how close they are and how big a jump they'd be from the last one. It picks at random from the best three, and never repeats an artist.

### The AI never picks songs

Language models can make up songs that don't exist. In Segue, the AI only reads the feeling. Ordinary, tested Swift code picks from a list of 164 songs in [`songs.json`](Segue/Resources/songs.json).

### Checking the AI

[`test-feelings.json`](SegueTests/test-feelings.json) has 50 sentences written the way people really type, like "my roommate ate my food AGAIN". A test measures how far the AI lands from the expected spot, and compares it with the word list and with always guessing the middle of the map.

The expected answers are a first draft for now. Results will go here once real people have rated the sentences.

## Being careful with feelings

- **Support first.** If someone writes that they may hurt themselves, Segue shows how to reach 988 instead of a playlist. A phrase list checks before the AI does, so this works on every phone. It can't catch everything.
- **No promises.** Segue is for enjoying music. It isn't therapy or medical advice.
- **Private.** Moods are read and saved on the phone. The diary keeps the feeling words, never the sentence you typed. There are no accounts, ads or analytics.

## Built with

| Job | Tool |
|---|---|
| Screens | SwiftUI |
| Reading feelings | Foundation Models |
| Diary and favorites | SwiftData |
| Tests | Swift Testing |

The covers and records are drawn in SwiftUI. There are no outside packages.

## Run it

You need a Mac with Xcode 26.2 or newer.

1. Clone this repo and open `Segue.xcodeproj`.
2. Choose an iPhone simulator, or your own iPhone on iOS 26.2 or newer.
3. Press **⌘R** to run, or **⌘U** to run the tests.

To try the AI, turn on Apple Intelligence on the iPhone, or on the Mac if you're using the simulator.

## Limits and what's next

- **Songs don't play inside the app yet.** "Open in Apple Music" searches for the song there. Next is MusicKit, for real album covers and playback.
- **Song moods are opinions.** The ratings in `songs.json` are hand-set starting points and need more listening.
- **English only** for now.
