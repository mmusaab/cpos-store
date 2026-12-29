# Breathe (CardputerOS store app, AGPL-3.0-or-later): a circle to breathe with, and the front LED following it.
import math
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
# phases: [name, seconds, from size 0..1, to size 0..1]
var PATTERNS = [
  ["Box 4-4-4-4", [["Breathe in", 4, 0, 1], ["Hold", 4, 1, 1], ["Breathe out", 4, 1, 0], ["Hold", 4, 0, 0]]],
  ["4-7-8", [["Breathe in", 4, 0, 1], ["Hold", 7, 1, 1], ["Breathe out", 8, 1, 0]]],
  ["Calm 4-6", [["Breathe in", 4, 0, 1], ["Breathe out", 6, 1, 0]]]]
var MINUTES = [1, 3, 5]
var pat = 0, mins = 1, on = false, t0 = 0, anim = nil
var land = W > H
var area = land ? W * 3 / 5 : W, cx = area / 2, cy = land ? H / 2 : (H - 80) / 2
var rmax = (land ? H : H - 80) / 2 - 8, rmin = rmax / 3
if rmax > area / 2 - 8 rmax = area / 2 - 8 end
var ring = ui.box(cx - rmax, cy - rmax, 2 * rmax, 2 * rmax, th.surface) ui.radius(ring, rmax)
var dot = ui.box(cx - rmin, cy - rmin, 2 * rmin, 2 * rmin, 0x30b0c7) ui.radius(dot, rmin)
var phase = ui.label("Ready") ui.font(phase, "title") ui.align(phase, "center")
var left = ui.label("") ui.align(left, "center") ui.color(left, th.muted) ui.font(left, "small")
var cx2 = land ? area : 0, cw = land ? W - area : W, y0 = land ? 8 : H - 76
if land
  ui.move(phase, cx2, 10) ui.size(phase, cw, 30)
  ui.move(left, cx2, 44) ui.size(left, cw, 20)
else
  ui.move(phase, 0, cy - 14) ui.size(phase, W, 30)
  ui.move(left, 0, y0 - 22) ui.size(left, W, 20)
end
var pb, mb, sb
def labels()
  ui.text(pb, PATTERNS[pat][0]) ui.text(mb, str(MINUTES[mins]) + " min") ui.text(sb, on ? "Stop" : "Start")
end
def set_size(f)
  var r = rmin + int((rmax - rmin) * f)
  ui.move(dot, cx - r, cy - r) ui.size(dot, 2 * r, 2 * r) ui.radius(dot, r)
end
def cycle_len() var n = 0 for p: PATTERNS[pat][1] n += p[1] end return n * 1000 end
def stop(done)
  on = false
  if anim != nil ui.cancel(anim) anim = nil end
  ui.led(nil) set_size(0)
  ui.text(phase, done ? "Well done" : "Ready") ui.text(left, "") labels()
end
def frame()
  var el = ui.ticks() - t0, total = MINUTES[mins] * 60000
  if el >= total stop(true) return end
  var c = el % cycle_len(), ps = PATTERNS[pat][1], i = 0
  while c >= ps[i][1] * 1000 c -= ps[i][1] * 1000 i += 1 end
  var p = ps[i], k = real(c) / (p[1] * 1000)
  var e = (1 - math.cos(k * math.pi)) / 2   # ease in and out
  var f = p[2] + (p[3] - p[2]) * e
  set_size(f)
  ui.text(phase, p[0] + "  " + str(p[1] - c / 1000))
  var s = (total - el) / 1000
  ui.text(left, str(s / 60) + ":" + (s % 60 < 10 ? "0" : "") + str(s % 60) + " left")
  var v = 20 + int(200 * f)   # the LED: dim teal to bright
  ui.led((v / 5) << 16 | (v * 7 / 10) << 8 | v)
end
def start()
  if on stop(false) return end
  on = true t0 = ui.ticks() labels() frame()
  anim = ui.timer(40, def () frame() end)
end
def save() ui.save(str(pat) + "," + str(mins)) end
var bw = land ? cw : (W - 12) / 3, bh = 34
pb = ui.button("", def () if !on pat = (pat + 1) % PATTERNS.size() labels() save() end end)
mb = ui.button("", def () if !on mins = (mins + 1) % MINUTES.size() labels() save() end end)
sb = ui.button("", def () start() end)
if land
  ui.move(pb, cx2, H - 3 * (bh + 6)) ui.move(mb, cx2, H - 2 * (bh + 6)) ui.move(sb, cx2, H - bh - 2)
  for b: [pb, mb, sb] ui.size(b, bw, bh) end
else
  ui.move(pb, 0, H - bh - 2) ui.move(mb, bw + 6, H - bh - 2) ui.move(sb, 2 * bw + 12, H - bh - 2)
  for b: [pb, mb, sb] ui.size(b, bw, bh) end
end
ui.bg(sb, th.accent)
ui.on_touch(ring, def (k, x, y) if k == "up" start() end end)
ui.on_key(def (k) if k == " " || k == "enter" start() return true end return false end)
ui.load(def (s)
  if s != nil
    import string
    var p = string.split(s, ",")
    if p.size() == 2 pat = int(p[0]) % PATTERNS.size() mins = int(p[1]) % MINUTES.size() end
  end
  labels()
end)
labels()
