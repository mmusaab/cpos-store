# Rebound (CardputerOS store app, AGPL-3.0-or-later): bounce the ball into the bricks.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var BW = W - 8, BH = H - 44
var board = ui.box(4, 40, BW, BH, th.surface)
var info = ui.label("")
ui.move(info, 4, 8)
var COLS = 10, ROWS = 5, CW = BW / COLS, CH = 14
var bricks = ui.grid(COLS, ROWS, CW, CH, board)
ui.move(bricks, (BW - COLS * CW) / 2, 24)
var bx0 = (BW - COLS * CW) / 2
var PW = 56, pad = ui.box(0, BH - 12, PW, 8, th.accent, board), ball = ui.box(0, 0, 8, 8, th.text, board)
ui.radius(ball, 4)
var px = 0, x = 0, y = 0, vx = 0, vy = 0, left = 0, lives = 3, score = 0, best = 0, run = false, t = nil, wall = [], lvl = 1
var COL = [0xff453a, 0xff9f0a, 0xffd60a, 0x30d158, 0x0a84ff]
def show() ui.text(info, "Score " + str(score) + "  Lives " + str(lives) + "  Best " + str(best) + (run ? "" : "   tap to serve")) end
def setpad(v) px = v < 0 ? 0 : (v > BW - PW ? BW - PW : v) ui.move(pad, px, BH - 12) end
def build()
  wall = [] left = COLS * ROWS
  for i: 0..COLS * ROWS - 1 wall.push(true) ui.cell(bricks, i % COLS, i / COLS, COL[i / COLS]) end
end
def park() x = px + PW / 2 - 4 y = BH - 22 ui.move(ball, x, y) end
def serve() if run return end run = true vx = ui.random(2) ? 3 : -3 vy = -3 - lvl / 2 show() end
var tick
def finish()
  run = false
  if t != nil ui.cancel(t) t = nil end
  if score > best best = score ui.save(str(best)) end
  ui.toast("Game over: " + str(score)) show()
end
tick = def ()
  if !run park() return end
  x += vx y += vy
  if x <= 0 x = 0 vx = -vx elif x >= BW - 8 x = BW - 8 vx = -vx end
  if y <= 0 y = 0 vy = -vy end
  if vy > 0 && y + 8 >= BH - 12 && y + 8 <= BH - 4 && x + 8 >= px && x <= px + PW
    vy = -vy
    var off = (x + 4 - px) - PW / 2
    vx = off / 6 if vx == 0 vx = ui.random(2) ? 1 : -1 end
  end
  if y > BH
    lives -= 1 run = false
    if lives <= 0 finish() return end
    park() show() return
  end
  var cx = (x + 4 - bx0) / CW, cy = (y + 4 - 24) / CH
  if y + 4 >= 24 && cx >= 0 && cx < COLS && cy >= 0 && cy < ROWS && wall[cy * COLS + cx]
    wall[cy * COLS + cx] = false ui.cell(bricks, cx, cy, nil) vy = -vy
    left -= 1 score += (ROWS - cy) * 10 show()
    if left == 0 lvl += 1 build() run = false park() show() end
  end
  ui.move(ball, x, y)
end
def start()
  lives = 3 score = 0 lvl = 1 run = false build() setpad((BW - PW) / 2) park() show()
  if t == nil t = ui.timer(33, tick) end
end
ui.on_touch(board, def (k, tx, ty)
  if t == nil start() return end
  setpad(tx - PW / 2)
  if k == "up" serve() end
end)
ui.on_key(def (k)
  if t == nil start() return true end
  if k == "left" || k == "," setpad(px - 16) return true end
  if k == "right" || k == "/" setpad(px + 16) return true end
  if k == "enter" || k == " " || k == "up" || k == ";" serve() return true end
  return false
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
start()
