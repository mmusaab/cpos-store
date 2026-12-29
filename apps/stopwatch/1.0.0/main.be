# Stopwatch & Timer (CardputerOS store app, AGPL-3.0-or-later). Both run while the app is open; at the end of a
# countdown the screen and the display's front LED flash until a tap or a key.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var flash = ui.box(0, 0, W, H, th.bg)
var mode = 0
var sw_on = false, sw_t0 = 0, sw_acc = 0, laps = []
var tm_set = 300000, tm_left = 300000, tm_on = false, tm_end = 0, ring = 0, ringt = nil
var big, sub, ab, bb, tab0, tab1, pre = [], adj = []
var PRE = [1, 3, 5, 10, 15, 30]
def two(n) return n < 10 ? "0" + str(n) : str(n) end
def fmt(ms, tenths)
  if ms < 0 ms = 0 end
  var s = ms / 1000, m = s / 60, h = m / 60
  var t = (h > 0 ? str(h) + ":" + two(m % 60) : two(m)) + ":" + two(s % 60)
  if tenths t += "." + str((ms / 100) % 10) end
  return t
end
def sw_now() return sw_acc + (sw_on ? ui.ticks() - sw_t0 : 0) end
def tm_now() return tm_on ? tm_end - ui.ticks() : tm_left end
def stop_ring()
  if ringt != nil ui.cancel(ringt) ringt = nil end
  ring = 0 ui.color(flash, th.bg) ui.led(nil)
end
def start_ring()
  ring = 40
  ringt = ui.timer(400, def ()
    ring -= 1
    var on = ring % 2 == 1
    ui.color(flash, on ? th.err : th.bg) ui.led(on ? 0xff2000 : nil)
    if ring <= 0 stop_ring() end
  end)
end
def laps_text()
  var n = (H - 150) / 20, t = ""
  if n < 1 n = 1 end
  var i = laps.size() - 1
  while i >= 0 && i >= laps.size() - n
    var prev = i > 0 ? laps[i - 1] : 0
    t += "Lap " + str(i + 1) + "   " + fmt(laps[i], true) + "   +" + fmt(laps[i] - prev, true) + "\n"
    i -= 1
  end
  return t
end
def paint()
  if mode == 0
    ui.text(big, fmt(sw_now(), true))
  else
    ui.text(big, fmt(tm_now() + 999, false))
  end
end
def labels()
  ui.text(ab, mode == 0 ? (sw_on ? "Stop" : "Start") : (tm_on ? "Pause" : "Start"))
  ui.text(bb, mode == 0 ? (sw_on ? "Lap" : "Reset") : "Reset")
  ui.text(sub, mode == 0 ? laps_text() : "")
  ui.bg(tab0, mode == 0 ? th.accent : th.surface) ui.bg(tab1, mode == 1 ? th.accent : th.surface)
  for b: pre ui.show(b, mode == 1) end
  for b: adj ui.show(b, mode == 1) end
  ui.show(sub, mode == 0)
  paint()
end
def save() ui.save(str(tm_set)) end
def act_a()
  stop_ring()
  if mode == 0
    if sw_on sw_acc = sw_now() sw_on = false else sw_t0 = ui.ticks() sw_on = true end
  else
    if tm_on tm_left = tm_now() tm_on = false
    elif tm_left > 0 tm_end = ui.ticks() + tm_left tm_on = true end
  end
  labels()
end
def act_b()
  stop_ring()
  if mode == 0
    if sw_on laps.push(sw_now()) else sw_acc = 0 laps = [] end
  else
    tm_on = false tm_left = tm_set
  end
  labels()
end
def set_timer(ms)
  stop_ring()
  if ms < 1000 ms = 1000 end
  if ms > 359999000 ms = 359999000 end
  tm_set = ms tm_left = ms tm_on = false save() labels()
end
def go(m) stop_ring() mode = m labels() end
var tw = (W - 6) / 2
tab0 = ui.button("Stopwatch", def () go(0) end) ui.move(tab0, 0, 0) ui.size(tab0, tw, 34)
tab1 = ui.button("Timer", def () go(1) end) ui.move(tab1, tw + 6, 0) ui.size(tab1, tw, 34)
big = ui.label("00:00.0") ui.font(big, "big") ui.align(big, "center")
ui.move(big, 0, 46) ui.size(big, W, 56)
sub = ui.label("") ui.font(sub, "small") ui.align(sub, "center")
ui.move(sub, 0, 108) ui.size(sub, W, H - 150)
var pw = (W - 5 * 6) / 6
for i: 0..5
  var m = PRE[i]
  var b = ui.button(str(m) + " min", def () set_timer(m * 60000) end)
  ui.move(b, i * (pw + 6), 108) ui.size(b, pw, 32) pre.push(b)
end
if H >= 190
  var aw = (W - 12) / 3
  var steps = [[-60000, "-1 min"], [60000, "+1 min"], [10000, "+10 s"]]
  for i: 0..2
    var d = steps[i][0]
    var b = ui.button(steps[i][1], def () set_timer((tm_on ? tm_now() : tm_left) + d) end)
    ui.move(b, i * (aw + 6), 146) ui.size(b, aw, 32) adj.push(b)
  end
end
ab = ui.button("Start", def () act_a() end) ui.move(ab, 0, H - 38) ui.size(ab, tw, 36)
bb = ui.button("Reset", def () act_b() end) ui.move(bb, tw + 6, H - 38) ui.size(bb, tw, 36)
ui.on_touch(flash, def (k, x, y) if k == "up" stop_ring() end end)
ui.on_key(def (k)
  if ring > 0 stop_ring() return true end
  if k == " " || k == "enter" act_a()
  elif k == "l" || k == "r" act_b()
  elif k == "tab" go(1 - mode)
  elif k == "+" && mode == 1 set_timer(tm_left + 60000)
  elif k == "-" && mode == 1 set_timer(tm_left - 60000)
  else return false end
  return true
end)
ui.timer(100, def ()
  if mode == 1 && tm_on && tm_now() <= 0
    tm_on = false tm_left = tm_set labels() start_ring() ui.toast("Time's up")
  end
  if sw_on || tm_on paint() end
end)
ui.load(def (s)
  if s != nil var v = int(s) if v >= 1000 tm_set = v tm_left = v end end
  labels()
end)
labels()
