# Canal Downs race art

Drop these in and the race uses them instead of the code-drawn placeholders:

- `horse.png`: a horizontal strip of frames, each **32 px wide** (any height,
  e.g. 32x24). Frame 1 is standing; the rest are the gallop cycle (4-6 frames).
  Side view, facing right. Shown about 16 px tall on the track.
- `horse_silks.png` (optional): the same strip with only the jockey's silks,
  painted white or light grey. The game tints it a different colour for each
  of the six horses, so one sprite covers the whole field.
- `track_bg.png`: a wide painting of the track (e.g. 600x96): sky, grandstand,
  crowd, rails and six dirt lanes. It scrolls with the camera. The lanes sit at
  y = 25 to 91, 11 px each, and the finish line is near x = 540.
