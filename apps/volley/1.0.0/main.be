# Volley (CardputerOS store app, AGPL-3.0-or-later): paddle tennis against the board, first to seven.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var BW = W - 8, BH = H - 44
var board = ui.box(4, 40, BW, BH, th.surface)
ui.box(BW / 2 - 1, 0, 2, BH, th.border, board)
var info = ui.label("")
ui.move(info, 4, 8)
var PH = 44, me = ui.box(6, 0, 8, PH, th.accent, board), cpu = ui.box(BW - 14, 0, 8, PH, th.err, board)
var ball = ui.box(0, 0, 8, 8, th.text, board)
ui.radius(ball, 4)
var my = 0, cy = 0, x = 0.0, y = 0.0, vx = 0.0, vy = 0.0, a = 0, b = 0, w = 0, run = false, t = nil, wait = 0
def show() ui.text(info, "You " + str(a) + " : " + str(b) + " Board    Wins " + str(w) + (run ? "" : "   tap to play")) end
def clamp(v) return v < 0 ? 0 : (v > BH - PH ? BH - PH : v) end
def setme(v) my = clamp(v) ui.move(me, 6, my) end
def serve(dir) x = BW / 2.0 y = BH / 2.0 vx = 3.0 * dir vy = (ui.random(5) - 2) * 1.0 wait = 20 end
def tick()
  if wait > 0 wait -= 1 ui.move(ball, int(x), int(y)) return end
  x += vx y += vy
  if y < 0 y = 0.0 vy = -vy elif y > BH - 8 y = BH - 8.0 vy = -vy end
  var aim = int(y) - PH / 2 + 4
  var sp = 3 + b / 3
  if vx > 0 if aim > cy + sp cy += sp elif aim < cy - sp cy -= sp end end
  cy = clamp(cy) ui.move(cpu, BW - 14, cy)
  if vx < 0 && x <= 14 && x >= 6 && y + 8 >= my && y <= my + PH
    vx = -vx * 1.06 vy = (y + 4 - my - PH / 2) / 5.0 x = 14.0
  end
  if vx > 0 && x + 8 >= BW - 14 && x + 8 <= BW - 6 && y + 8 >= cy && y <= cy + PH
    vx = -vx * 1.06 vy = (y + 4 - cy - PH / 2) / 5.0 x = BW - 22.0
  end
  if vx > 9 vx = 9.0 elif vx < -9 vx = -9.0 end
  if x < -8 b += 1 serve(1) show()
  elif x > BW a += 1 serve(-1) show() end
  if a == 7 || b == 7
    run = false ui.cancel(t) t = nil
    if a == 7 w += 1 ui.save(str(w)) ui.toast("You win " + str(a) + ":" + str(b)) else ui.toast("The board wins " + str(b) + ":" + str(a)) end
    show() return
  end
  ui.move(ball, int(x), int(y))
end
def start()
  if run return end
  a = 0 b = 0 run = true setme((BH - PH) / 2) cy = (BH - PH) / 2 serve(1)
  t = ui.timer(33, tick) show()
end
ui.on_touch(board, def (k, tx, ty) if !run if k == "up" start() end return end setme(ty - PH / 2) end)
ui.on_key(def (k)
  if !run if k == "enter" || k == " " start() return true end return false end
  if k == "up" || k == ";" setme(my - 14) return true end
  if k == "down" || k == "." setme(my + 14) return true end
  return false
end)
ui.load(def (s) if s != nil w = int(s) end show() end)
setme((BH - PH) / 2)
show()
