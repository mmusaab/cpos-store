# Glide (CardputerOS store app, AGPL-3.0-or-later): stay inside the winding cave.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var BW = W - 8, BH = H - 44
var board = ui.box(4, 40, BW, BH, 0x3a2a1a)
var info = ui.label("")
ui.move(info, 4, 8)
var SL = 12, SW = BW / SL + 1, gap = []
var cols = []
for i: 0..SL
  cols.push(ui.box(i * SW, 0, SW, BH, th.bg, board))
  gap.push(0)
end
var me = ui.box(40, 0, 12, 8, th.accent, board)
ui.radius(me, 3)
var mid = 0, gh = 0, y = 0.0, vy = 0.0, up = false, off = 0, score = 0, best = 0, run = false, t = nil, head = 0
def show() ui.text(info, "Distance " + str(score / 10) + "   Best " + str(best) + (run ? "" : "   tap to start")) end
def newslice(i)
  mid += ui.random(41) - 20
  var lo = gh / 2 + 4, hi = BH - gh / 2 - 4
  if mid < lo mid = lo end
  if mid > hi mid = hi end
  gap[i] = mid
end
def draw()
  for k: 0..SL
    var i = (head + k) % (SL + 1)
    ui.move(cols[i], k * SW - off, gap[i] - gh / 2) ui.size(cols[i], SW, gh)
  end
end
def over()
  run = false ui.cancel(t) t = nil
  var s = score / 10
  if s > best best = s ui.save(str(best)) end
  ui.toast("Crashed at " + str(s)) show()
end
def tick()
  score += 1
  if score % 150 == 0 && gh > 44 gh -= 4 end
  vy += up ? -0.6 : 0.5
  if vy > 5 vy = 5.0 end
  if vy < -5 vy = -5.0 end
  y += vy
  off += 3
  if off >= SW off -= SW newslice(head) head = (head + 1) % (SL + 1) end
  draw()
  var i = (head + (40 + 6 + off) / SW) % (SL + 1)
  ui.move(me, 40, int(y))
  if y < gap[i] - gh / 2 || y + 8 > gap[i] + gh / 2 over() return end
  if score % 10 == 0 show() end
end
def start()
  if run return end
  gh = BH * 2 / 3 mid = BH / 2 off = 0 head = 0
  for i: 0..SL gap[i] = mid end
  y = BH / 2.0 vy = 0.0 score = 0 run = true up = false
  draw() t = ui.timer(33, tick) show()
end
ui.on_touch(board, def (k, x, yy)
  if !run if k == "up" start() end return end
  up = k != "up"
end)
ui.on_key(def (k)
  if k == " " || k == "enter" || k == "up" || k == ";"
    if !run start() else up = true ui.timer(180, def () up = false end, false) end
    return true
  end
  return false
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
gh = BH * 2 / 3 mid = BH / 2
for i: 0..SL gap[i] = mid end
draw()
show()
