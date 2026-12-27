#!/bin/sh
# Run from the repository root with ImageMagick 7. The outer pixels match
# HomeScene's background so the same overlay rounds any poster on Roku.
set -eu
mkdir -p images
magick -size 368x207 gradient:'#00000012-#000000ed' -channel A -evaluate Pow 0.95 +channel \
    -fill none -stroke '#080C13' -strokewidth 44 -draw 'roundrectangle -22,-22 389,228 42,42' \
    -stroke '#ffffff26' -strokewidth 1 -draw 'roundrectangle 0,0 367,206 20,20' -strip PNG32:images/shade.png
magick -size 368x207 xc:none -fill none -stroke white -strokewidth 4 \
    -draw 'roundrectangle 2,2 365,204 18,18' -strip PNG32:images/focus.png
magick -size 60x28 xc:none \
    -fill '#CA1835' -draw 'roundrectangle 0,0 59,27 14,14' -strip PNG32:images/live.png
magick -size 112x28 xc:none -fill '#D5D8DD' -draw 'roundrectangle 0,0 111,27 14,14' -strip PNG32:images/upcoming.png
magick -size 64x64 xc:none -fill '#000000aa' -draw 'circle 32,32 32,0' -fill white \
    -draw 'polygon 23,13 47,13 43,18 43,30 49,37 37,37 35,54 33,37 21,37 27,30 27,18' \
    -distort SRT '32,32 1 35 30,30' -resize 32x32 -strip PNG32:images/pin.png
magick -size 64x64 xc:none -fill white -draw 'polygon 12,5 57,32 12,59' -resize 26x26 -strip PNG32:images/play.png
magick -size 64x64 xc:none -fill none -stroke white -strokewidth 5 \
    -draw 'circle 32,32 32,5 polyline 32,14 32,32 45,40' -resize 26x26 -strip PNG32:images/clock.png
magick -size 64x64 xc:none -stroke white -strokewidth 4 -fill none -draw 'roundrectangle 5,10 59,54 6,6' \
    -stroke none -fill white -draw 'circle 21,24 21,19 polygon 8,49 24,33 31,40 43,26 56,42 56,51 8,51' -resize 26x26 -strip PNG32:images/photo.png
magick -size 64x64 xc:none -stroke white -strokewidth 4 -fill none -draw 'roundrectangle 5,24 59,56 5,5 line 10,16 54,16 line 16,8 48,8' \
    -resize 26x26 -strip PNG32:images/collection.png
