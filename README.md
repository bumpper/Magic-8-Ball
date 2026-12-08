# Magic 8 Ball

A free, self-contained web version of the classic Magic 8 Ball toy. Ask a yes-or-no
question, then tap the ball — or give your phone a firm shake — and one of the 20
traditional answers floats up in the window.

![Magic 8 Ball](magic8ball.png)

## Try it

Open `magic8ball.html` in any modern browser, or try it live at
<https://radius.center/magic8ball/>.

No build step, no frameworks, no dependencies — just HTML, CSS and a little JavaScript.

## Features

- **The classic 20 answers** — 10 positive, 5 non-committal and 5 negative replies,
  chosen at random (50% yes, 25% maybe, 25% no).
- **Tap or shake** — tap anywhere on the ball, or shake your phone. On iOS the browser
  asks for motion-sensor permission on your first tap; the shake feature requires HTTPS.
- **Dark and light mode** — toggle in the top corner; your choice is remembered.
- **Made for phones** — enlarged controls and text on small screens.
- **Sound and animation** — the ball shakes and answers float up, with a shake sound.
- **Help page** — `help.html` explains how to use the app, the toy's history, all 20
  answers, question tips and fun ways to play.

## How to use it

1. **Ask a yes-or-no question.** Think it clearly or say it aloud, for example:
   "Should I call them today?"
2. **Tap the ball.** On a phone you can also give the device a firm shake.
3. **Read your answer.** The reply floats up in the window.
4. **Ask again whenever you like.** Every tap picks a fresh, random answer.

## The 20 answers

| Positive (10) | Non-committal (5) | Negative (5) |
| --- | --- | --- |
| It is certain | Reply hazy, try again | Don't count on it |
| It is decidedly so | Ask again later | My reply is no |
| Without a doubt | Better not tell you now | My sources say no |
| Yes definitely | Cannot predict now | Outlook not so good |
| You may rely on it | Concentrate and ask again | Very doubtful |
| As I see it, yes | | |
| Most likely | | |
| Outlook good | | |
| Yes | | |
| Signs point to yes | | |

## A little history

The Magic 8 Ball was invented in 1946 by Albert C. Carter, whose mother worked as a
clairvoyant and used a spirit-writing device. Carter built a liquid-filled cylinder he
called the Syco-Seer, in which an answer would float into view when it was turned over.

With investors Max Levinson and Abe Bookman — who together formed Alabe Crafts — the
device was briefly sold as an iridescent crystal ball. Then in 1950, Chicago's Brunswick
Billiards asked Alabe to make a version shaped like the familiar black-and-white 8 ball.
The icon was born.

Inside the real toy sits a white 20-sided die (an icosahedron) floating in dark-blue dyed
alcohol. Each face carries one of the answers in raised letters; turning the ball
window-up presses a face against the window, and the raised letters displace the dye so
the reply reads as white wording on blue. Dr. Lucien Cohen, a psychology professor at the
University of Cincinnati, wrote the original 20 responses.

Alabe sold the toy to Ideal Toys in 1971; Tyco took over in 1987 and Mattel in 1997. About
a million were sold a year as of 2015, and the ball earned a spot in the National Toy Hall
of Fame in 2018. It even had a famous cameo in *Toy Story* (1995), where it told Woody
"Don't count on it."

Read more in the app's [help page](help.html) or on
[Wikipedia](https://en.wikipedia.org/wiki/Magic_8_Ball).

## Files

| File | Purpose |
| --- | --- |
| `magic8ball.html` | The app (self-contained HTML/CSS/JS) |
| `index.html` | Landing page that redirects to `magic8ball.html` with a mobile viewport |
| `help.html` | Help, history, answers, tips and FAQ |
| `magic8ball.png` | The ball artwork |
| `shake.wav` | Shake sound |
| `favicon.png`, `favicon.ico` | Site icons |
| `DEMO.html` | Demo page |
| `tauri/` | Optional desktop wrapper (Tauri) |

## Running locally

Because the shake-to-answer feature uses the DeviceMotion API, it only works over HTTPS
(or on `localhost`). For quick local previews, serve the folder instead of opening the
file directly:

```sh
npx serve .
# or
python -m http.server
```

Tapping the ball works everywhere, even over `file://`.

## License

[MIT](LICENSE)

## Disclaimer

This is a free fan tribute using the classic 20 responses. It is not affiliated with or
endorsed by Mattel, the current maker of the toy. For entertainment only — not medical,
legal, financial or safety advice.
