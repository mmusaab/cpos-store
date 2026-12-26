# Stack (CardputerOS store app, AGPL-3.0-or-later): falling four-cell shapes; full rows clear.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var C = (H - 8) / 20
var g = ui.grid(10, 20, C, C)
var gx = (W - 10 * C) / 2
ui.move(g, gx, 4)
ui.bg(g, th.surface)
var info = ui.label("")
ui.move(info, 4, 8)
ui.font(info, "small")
var nx = ui.grid(4, 4, C, C)
ui.move(nx, gx + 10 * C + 12, 30)
# shapes: 4 cells (x, y) in a 4x4 box, turned by (x, y) -> (3 - y, x) for I, else in 3x3
var SH = [[[0,1],[1,1],[2,1],[3,1]], [[0,0],[1,0],[0,1],[1,1]], [[1,0],[0,1],[1,1],[2,1]], [[0,0],[0,1],[1,1],[2,1]],
          [[2,0],[0,1],[1,1],[2,1]], [[1,0],[2,0],[0,1],[1,1]], [[0,0],[1,0],[1,1],[2,1]]]
var COL = [0x64d2ff, 0xffd60a, 0xbf5af2, 0x0a84ff, 0xff9f0a, 0x30d158, 0xff453a]
var well = [], cur = [], kind = 0, nxt = 0, px = 0, py = 0, score = 0, lines = 0, best = 0, run = false, t = nil, bag = []
def show() ui.text(info, "Score " + str(score) + "\nRows " + str(lines) + "\nBest " + str(best) + (run ? "" : "\n\nEnter / tap\nto start")) end
def pick()
  if bag.size() == 0 bag = [0, 1, 2, 3, 4, 5, 6] end
  var i = ui.random(bag.size()) var k = bag[i] bag.remove(i) return k
end
def shape(k) var s = [] for c: SH[k] s.push([c[0], c[1]]) end return s end
def fits(s, x, y)
  for c: s
    var cx = c[0] + x, cy = c[1] + y
    if cx < 0 || cx > 9 || cy > 19 return false end
    if cy >= 0 && well[cy * 10 + cx] != 0 return false end
  end
  return true
end
def paint(s, x, y, col) for c: s if c[1] + y >= 0 ui.cell(g, c[0] + x, c[1] + y, col) end end end
def shownext()
  ui.fill(nx)
  for c: SH[nxt] ui.cell(nx, c[0], c[1], COL[nxt]) end
end
var stop
def spawn()
  kind = nxt nxt = pick() shownext()
  cur = shape(kind) px = 3 py = -1
  if !fits(cur, px, py) stop() return end
  paint(cur, px, py, COL[kind])
end
def speed() var ms = 700 - (lines / 10) * 60 return ms < 120 ? 120 : ms end
def fall()
  if !run return end
  paint(cur, px, py, nil)
  if fits(cur, px, py + 1) py += 1 paint(cur, px, py, COL[kind]) return end
  paint(cur, px, py, COL[kind])
  for c: cur if c[1] + py >= 0 well[(c[1] + py) * 10 + c[0] + px] = kind + 1 end end
  var full = 0, y = 19
  while y >= 0
    var n = 0 for x: 0..9 if well[y * 10 + x] != 0 n += 1 end end
    if n == 10
      full += 1
      var yy = y while yy > 0 for x: 0..9 well[yy * 10 + x] = well[(yy - 1) * 10 + x] end yy -= 1 end
      for x: 0..9 well[x] = 0 end
    else y -= 1 end
  end
  if full > 0
    var old = lines / 10
    lines += full score += [0, 100, 300, 500, 800][full] * (old + 1)
    for i: 0..199 var v = well[i] ui.cell(g, i % 10, i / 10, v ? COL[v - 1] : nil) end
    if lines / 10 != old ui.cancel(t) t = ui.timer(speed(), fall) end
    show()
  end
  spawn()
end
stop = def ()
  run = false
  if t != nil ui.cancel(t) t = nil end
  if score > best best = score ui.save(str(best)) end
  ui.toast("Game over: " + str(score)) show()
end
def start()
  well = [] for i: 0..199 well.push(0) end
  ui.fill(g) score = 0 lines = 0 run = true bag = []
  nxt = pick() spawn() show()
  if t != nil ui.cancel(t) end
  t = ui.timer(speed(), fall)
end
def shift(d)
  paint(cur, px, py, nil)
  if fits(cur, px + d, py) px += d end
  paint(cur, px, py, COL[kind])
end
def turn()
  if kind == 1 return end
  var m = kind == 0 ? 3 : 2, s = []
  for c: cur s.push([m - c[1], c[0]]) end
  paint(cur, px, py, nil)
  for k: [0, -1, 1, -2, 2] if fits(s, px + k, py) cur = s px += k break end end
  paint(cur, px, py, COL[kind])
end
def drop()
  paint(cur, px, py, nil)
  while fits(cur, px, py + 1) py += 1 score += 1 end
  paint(cur, px, py, COL[kind]) fall()
end
ui.on_key(def (k)
  if !run if k == "enter" || k == " " start() return true end return false end
  if k == "left" || k == "," shift(-1) return true end
  if k == "right" || k == "/" shift(1) return true end
  if k == "up" || k == ";" turn() return true end
  if k == "down" || k == "." fall() return true end
  if k == "enter" || k == " " drop() return true end
  return false
end)
ui.on_touch(g, def (k, x, y)
  if k != "down" return end
  if !run start() return end
  if y > 16 * C drop() elif x < 3 * C shift(-1) elif x > 7 * C shift(1) else turn() end
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
show()
