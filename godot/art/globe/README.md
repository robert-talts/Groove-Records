# Globe

`land.png` is the world map for the franchise globe: 512x256, equirectangular
(north up, longitude -180 to 180). White is land, grey is shallow water near the
coast, black is ocean.

It was made from the land/sea mask in the global-land-mask package (MIT licence),
which is built from NOAA's GLOBE elevation data (public domain), block-averaged
down to 512x256.
