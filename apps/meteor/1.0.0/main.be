# Meteor (CardputerOS store app, AGPL-3.0-or-later): dodge the falling rocks.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var BW = W - 8, BH = H - 44
var board = ui.box(4, 40, BW, BH, 0x0b0b1a)
var info = ui.label("")
ui.move(info, 4, 8)
var SW = 20, ship = ui.box(0, BH - 18, SW, 12, th.accent, board)
ui.radius(ship, 4)
var N = 8, rocks = [], rx = [], ry = [], rv = [], rs = []
for i: 0..N - 1
  var s = 10 + ui.random(14)
  var b = ui.box(0, -40, s, s, 0x8e8e93, board) ui.radius(b, s / 2)
  rocks.push(b) rx.push(0) ry.push(-40 - ui.random(BH)) rv.push(2) rs.push(s)
end
var sx = 0, dir = 0, score = 0, best = 0, run = false, t = nil, t0 = 0
def show() ui.text(info, "Time " + str(score / 30) + " s   Best " + str(best) + " s" + (run ? "" : "   tap to start")) end
def setship(v) sx = v < 0 ? 0 : (v > BW - SW ? BW - SW : v) ui.move(ship, sx, BH - 18) end
def drop(i) rx[i] = ui.random(BW - rs[i]) ry[i] = -rs[i] - ui.random(BH / 2) rv[i] = 2 + ui.random(2 + score / 300) end
def over()
  run = false ui.cancel(t) t = nil
  var s = score / 30
  if s > best best = s ui.save(str(best)) end
  ui.toast("Hit after " + str(s) + " s") show()
end
def tick()
  score += 1
  if dir != 0 setship(sx + dir * 5) end
  for i: 0..N - 1
    ry[i] += rv[i]
    if ry[i] > BH drop(i) end
    ui.move(rocks[i], rx[i], ry[i])
    var s = rs[i]
    if ry[i] + s > BH - 16 && ry[i] < BH - 6 && rx[i] + s - 3 > sx && rx[i] + 3 < sx + SW over() return end
  end
  if score % 30 == 0 show() end
end
def start()
  if run return end
  score = 0 run = true dir = 0 setship((BW - SW) / 2)
  for i: 0..N - 1 drop(i) ry[i] -= BH / 2 end
  t = ui.timer(33, tick) show()
end
ui.on_touch(board, def (k, x, y)
  if !run if k == "up" start() end return end
  if k == "up" dir = 0 else setship(x - SW / 2) end
end)
ui.on_key(def (k)
  if !run if k == "enter" || k == " " start() return true end return false end
  if k == "left" || k == "," setship(sx - 14) return true end
  if k == "right" || k == "/" setship(sx + 14) return true end
  return false
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
show()
