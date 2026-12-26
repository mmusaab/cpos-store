# LED Colour (CardputerOS store app, AGPL-3.0-or-later): the display board's front LED colour, kept in the display's
# settings (ui.led_mood). "Keep on" leaves it lit after the app closes; notifications still take over.
var W = ui.width(), H = ui.height()
ui.layout("column")
var th = ui.theme()
var PRE = [0xFF0000, 0xFF6A00, 0xFFD000, 0x00FF00, 0x00FFD0, 0x0060FF, 0x8000FF, 0xFF00A0, 0xFFFFFF]
var m = ui.led_mood(), col = m[0], keep = m[1]
var top = ui.group()
var prev = ui.label("", top)
ui.size(prev, 100, 34) ui.radius(prev, 8) ui.align(prev, "center")
var kb
kb = ui.button("", def () keep = !keep ui.led_mood(col, keep) ui.text(kb, keep ? "Keep on: yes" : "Keep on: no") end, top)
ui.text(kb, keep ? "Keep on: yes" : "Keep on: no")
def tohex(c) import string return string.format("#%06X", c) end
def hsv(h, s, v)
  # h 0..359, s and v 0..100 -> 0xRRGGBB
  var c = v * s * 255 / 10000, x = c * (60 - (h % 120 - 60 < 0 ? 60 - h % 120 : h % 120 - 60)) / 60, mm = v * 255 / 100 - c
  var r = 0, g = 0, b = 0, k = h / 60
  if k == 0 r = c g = x elif k == 1 r = x g = c elif k == 2 g = c b = x elif k == 3 g = x b = c elif k == 4 r = x b = c else r = c b = x end
  return (r + mm) << 16 | (g + mm) << 8 | (b + mm)
end
def tohsv(c)
  var r = c >> 16 & 255, g = c >> 8 & 255, b = c & 255
  var mx = r > g ? (r > b ? r : b) : (g > b ? g : b), mn = r < g ? (r < b ? r : b) : (g < b ? g : b), d = mx - mn, h = 0
  if d > 0
    if mx == r h = (60 * (g - b) / d + 360) % 360 elif mx == g h = 60 * (b - r) / d + 120 else h = 60 * (r - g) / d + 240 end
  end
  return [h, mx > 0 ? d * 100 / mx : 0, mx * 100 / 255]
end
var hs, ss, vs
def apply(c, set)
  col = c ui.bg(prev, c) ui.text(prev, tohex(c)) ui.led_mood(c, keep)
  ui.color(prev, ((c >> 16 & 255) * 3 + (c >> 8 & 255) * 6 + (c & 255)) / 10 > 140 ? 0 : 0xffffff)
  if set var v = tohsv(c) ui.value(hs, v[0]) ui.value(ss, v[1]) ui.value(vs, v[2]) end
end
def moved(x) apply(hsv(ui.value(hs), ui.value(ss), ui.value(vs)), false) end
ui.label("Hue") hs = ui.slider(0, 359, 0, moved)
ui.label("Saturation") ss = ui.slider(0, 100, 100, moved)
ui.label("Brightness") vs = ui.slider(0, 100, 100, moved)
var pg = ui.group()
for c0: PRE
  var c = c0
  var b = ui.button(" ", def () apply(c, true) end, pg)
  ui.bg(b, c) ui.size(b, 40, 34)
end
ui.button("Off", def () apply(0, true) end, pg)
apply(col, true)
