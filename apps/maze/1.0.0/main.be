# Maze (CardputerOS store app, AGPL-3.0-or-later): a new maze each round (depth-first carving); arrows or a swipe
# run along a corridor to the next turning.
import json
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var LEVELS = [[6, 4], [8, 5], [10, 6], [12, 7], [14, 8], [16, 9], [18, 10]]
var lv = 0, gw = 13, gh = 9, C = 10, passable = [], seen = [], px = 1, py = 1, t0 = 0, done = false
var best = {}, g = nil, info, sx = 0, sy = 0
var run   # written below newgame
var WALL = 0x48484a, PATH = 0x101012, TRAIL = 0x24395c, EXIT = 0x30d158
def at(x, y) return y * gw + x end
def color(x, y)
  var i = at(x, y)
  if x == px && y == py return th.accent end
  if x == gw - 2 && y == gh - 2 return EXIT end
  if !passable[i] return WALL end
  return seen[i] ? TRAIL : PATH
end
def draw(x, y) ui.cell(g, x, y, color(x, y)) end
def status()
  var b = best.find(str(lv), 0)
  ui.text(info, "Level " + str(lv + 1) + (b > 0 ? "   best " + str(b) + " s" : ""))
end
def carve()
  var mc = LEVELS[lv][0], mr = LEVELS[lv][1]
  gw = 2 * mc + 1 gh = 2 * mr + 1
  passable = [] seen = []
  for i: 0..gw * gh - 1 passable.push(false) seen.push(false) end
  var stack = [[0, 0]], visited = {}
  visited[0] = true passable[at(1, 1)] = true
  var D = [[1, 0], [-1, 0], [0, 1], [0, -1]]
  while stack.size() > 0
    var c = stack[stack.size() - 1], nbr = []
    for d: D
      var nx = c[0] + d[0], ny = c[1] + d[1]
      if nx >= 0 && ny >= 0 && nx < mc && ny < mr && !visited.contains(ny * mc + nx) nbr.push([nx, ny]) end
    end
    if nbr.size() == 0 stack.pop() continue end
    var n = nbr[ui.random(nbr.size())]
    visited[n[1] * mc + n[0]] = true
    passable[at(c[0] + n[0] + 1, c[1] + n[1] + 1)] = true   # the wall between: (2c+1 + 2n+1) / 2
    passable[at(2 * n[0] + 1, 2 * n[1] + 1)] = true
    stack.push(n)
  end
end
def newgame()
  carve()
  C = W / gw
  if C > (H - 24) / gh C = (H - 24) / gh end
  if g != nil ui.delete(g) end
  g = ui.grid(gw, gh, C, C) ui.move(g, (W - gw * C) / 2, 24 + (H - 24 - gh * C) / 2)
  ui.on_touch(g, def (k, x, y)
    if k == "down" sx = x sy = y return end
    if k != "up" return end
    var dx = x - sx, dy = y - sy, ax = dx < 0 ? -dx : dx, ay = dy < 0 ? -dy : dy
    if ax < 12 && ay < 12   # a tap: towards the tapped side of the runner
      dx = x / C - px dy = y / C - py ax = dx < 0 ? -dx : dx ay = dy < 0 ? -dy : dy
      if ax == 0 && ay == 0 return end
    end
    if ax > ay run(dx > 0 ? 1 : -1, 0) else run(0, dy > 0 ? 1 : -1) end
  end)
  px = 1 py = 1 done = false t0 = 0
  seen[at(1, 1)] = true
  for y: 0..gh - 1 for x: 0..gw - 1 draw(x, y) end end
  status()
end
def exits(x, y)
  var n = 0
  for d: [[1, 0], [-1, 0], [0, 1], [0, -1]] if passable[at(x + d[0], y + d[1])] n += 1 end end
  return n
end
run = def (dx, dy)
  if done return end
  if t0 == 0 t0 = ui.ticks() end
  var moved = false
  while passable[at(px + dx, py + dy)]
    var ox = px, oy = py
    px += 2 * dx py += 2 * dy
    seen[at(ox + dx, oy + dy)] = true seen[at(px, py)] = true
    draw(ox, oy) draw(ox + dx, oy + dy) draw(px, py)
    moved = true
    if (px == gw - 2 && py == gh - 2) || exits(px, py) != 2 break end
    # a bend: follow it
    if !passable[at(px + dx, py + dy)]
      var t = [[dy, dx], [-dy, -dx]]
      for d: t if passable[at(px + d[0], py + d[1])] dx = d[0] dy = d[1] break end end
    end
  end
  if moved && px == gw - 2 && py == gh - 2
    done = true
    var s = (ui.ticks() - t0) / 1000 + 1, k = str(lv)
    if best.find(k, 0) == 0 || s < best[k] best[k] = s ui.save(json.dump(best)) end
    ui.toast("Out in " + str(s) + " s" + (lv + 1 < LEVELS.size() ? ": next level" : ""))
    if lv + 1 < LEVELS.size() lv += 1 end
    ui.timer(1200, def () newgame() end, false)
  end
end
info = ui.label("") ui.font(info, "small") ui.color(info, th.muted) ui.move(info, 0, 2) ui.size(info, W - 180, 20)
var lb = ui.button("Level", def () lv = (lv + 1) % LEVELS.size() newgame() end)
ui.move(lb, W - 172, 0) ui.size(lb, 84, 22)
var nb = ui.button("New", def () newgame() end)
ui.move(nb, W - 84, 0) ui.size(nb, 84, 22)
ui.on_key(def (k)
  if k == "up" || k == ";" run(0, -1)
  elif k == "down" || k == "." run(0, 1)
  elif k == "left" || k == "," run(-1, 0)
  elif k == "right" || k == "/" run(1, 0)
  else return false end
  return true
end)
ui.load(def (s)
  if s != nil var m = json.load(s) if isinstance(m, map) best = m end end
  status()
end)
newgame()
