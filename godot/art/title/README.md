# Title screen backdrop

Drop one of these here and it plays behind the logo and menu on the title screen:

- `title_loop.ogv`: a looping video (Ogg Theora, 1280x720 or 1920x1080, 10-20 s,
  no audio needed). Convert from MP4 with:
  `ffmpeg -i loop.mp4 -c:v libtheora -q:v 8 -an title_loop.ogv`
- `title_bg.png`: a still image (16:9).

Keep the centre fairly calm: the logo sits near the top and the menu in the middle.
Without either file, the title shows the live canal street at night.
