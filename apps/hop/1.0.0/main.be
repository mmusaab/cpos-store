# Hop (CardputerOS store app, AGPL-3.0-or-later): jump the oncoming blocks.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var BW = W - 8, BH = H - 44, GY = BH - 24
var board = ui.box(4, 40, BW, BH, th.surface)
ui.box(0, GY, BW, 2, th.muted, board)
var info = ui.label("")
ui.move(info, 4, 8)
var PX = 30, me = ui.box(PX, GY - 18, 14, 18, th.accent, board)
ui.radius(me, 3)
var N = 3, ob = [], ox = [], ow = [], oh = []
for i: 0..N - 1 ob.push(ui.box(-40, GY - 20, 12, 20, th.err, board)) ox.push(-40) ow.push(12) oh.push(20) end
var py = 0.0, vy = 0.0, speed = 4, score = 0, best = 0, run = false, t = nil
def show() ui.text(info, "Score " + str(score / 10) + "   Best " + str(best) + (run ? "" : "   tap to start")) end
def place(i, from)
  ow[i] = 10 + ui.random(14) oh[i] = 14 + ui.random(22)
  ox[i] = from + 120 + ui.random(160)
  ui.size(ob[i], ow[i], oh[i]) ui.move(ob[i], ox[i], GY - oh[i])
end
def jump() if run && py == 0 vy = 9.0 end end
def over()
  run = false ui.cancel(t) t = nil
  var s = score / 10
  if s > best best = s ui.save(str(best)) end
  ui.toast("Bumped at " + str(s)) show()
end
def tick()
  score += 1
  if score % 200 == 0 speed += 1 end
  if py > 0 || vy > 0 py += vy vy -= 0.7 if py <= 0 py = 0 vy = 0 end end
  ui.move(me, PX, GY - 18 - int(py))
  var far = 0
  for i: 0..N - 1 if ox[i] > far far = ox[i] end end
  for i: 0..N - 1
    ox[i] -= speed
    if ox[i] + ow[i] < 0 place(i, far > BW ? far : BW) end
    ui.move(ob[i], ox[i], GY - oh[i])
    if ox[i] < PX + 12 && ox[i] + ow[i] > PX + 2 && int(py) < oh[i] - 2 over() return end
  end
  if score % 10 == 0 show() end
end
def start()
  if run return end
  score = 0 speed = 4 py = 0.0 vy = 0.0 run = true
  var f = BW
  for i: 0..N - 1 place(i, f) f = ox[i] end
  t = ui.timer(33, tick) show()
end
ui.on_touch(board, def (k, x, y) if k == "down" if run jump() else start() end end end)
ui.on_key(def (k)
  if k == " " || k == "enter" || k == "up" || k == ";" if run jump() else start() end return true end
  return false
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
show()
