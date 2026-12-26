# Trail (CardputerOS store app, AGPL-3.0-or-later): steer a growing line to the dots.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var C = 16
var cols = W / C, rows = (H - 40) / C
var info = ui.label("")
ui.move(info, 4, 8)
var g = ui.grid(cols, rows, C, C)
ui.move(g, (W - cols * C) / 2, 40)
ui.bg(g, th.surface)
var body = [], dx = 1, dy = 0, ndx = 1, ndy = 0, food = nil, score = 0, best = 0, t = nil, run = false, ms = 190
def show() ui.text(info, "Score " + str(score) + "   Best " + str(best) + (run ? "" : "   - Enter or tap to start")) end
def place()
  while true
    var x = ui.random(cols), y = ui.random(rows), hit = false
    for p: body if p[0] == x && p[1] == y hit = true break end end
    if !hit food = [x, y] ui.cell(g, x, y, th.warn) return end
  end
end
def stop()
  run = false
  if t != nil ui.cancel(t) t = nil end
  if score > best best = score ui.save(str(best)) end
  ui.toast("Game over: " + str(score))
  show()
end
def step()
  dx = ndx dy = ndy
  var h = body[body.size() - 1]
  var x = h[0] + dx, y = h[1] + dy
  if x < 0 || y < 0 || x >= cols || y >= rows stop() return end
  for i: 1..body.size() - 1 if body[i][0] == x && body[i][1] == y stop() return end end
  body.push([x, y])
  ui.cell(g, h[0], h[1], th.ok)
  ui.cell(g, x, y, th.accent)
  if x == food[0] && y == food[1]
    score += 1 place() show()
    if ms > 80 && score % 3 == 0 ms -= 10 ui.cancel(t) t = ui.timer(ms, step) end
  else
    var tl = body[0] body.remove(0) ui.cell(g, tl[0], tl[1], nil)
  end
end
def start()
  ui.fill(g)
  body = [[2, rows / 2], [3, rows / 2], [4, rows / 2]]
  for p: body ui.cell(g, p[0], p[1], th.ok) end
  dx = 1 dy = 0 ndx = 1 ndy = 0 score = 0 ms = 190 run = true
  place() show()
  if t != nil ui.cancel(t) end
  t = ui.timer(ms, step)
end
def turn(x, y)
  if !run start() return end
  if x != 0 && dx == 0 ndx = x ndy = 0 end
  if y != 0 && dy == 0 ndy = y ndx = 0 end
end
ui.on_key(def (k)
  if k == "up" || k == ";" turn(0, -1) return true end
  if k == "down" || k == "." turn(0, 1) return true end
  if k == "left" || k == "," turn(-1, 0) return true end
  if k == "right" || k == "/" turn(1, 0) return true end
  if k == "enter" || k == " " if !run start() end return true end
  return false
end)
ui.on_touch(g, def (k, x, y)
  if k != "down" return end
  if !run start() return end
  var h = body[body.size() - 1]
  var cx = x / C - h[0], cy = y / C - h[1]
  if dx != 0 turn(0, cy < 0 ? -1 : 1) else turn(cx < 0 ? -1 : 1, 0) end
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
show()
