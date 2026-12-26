# Mines (CardputerOS store app, AGPL-3.0-or-later): open every cell that is not a mine.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var C = 24, N = 18
var cols = W / C, rows = (H - 44) / C
if cols > 16 cols = 16 end
if rows > 10 rows = 10 end
N = cols * rows / 6
var info = ui.label("")
ui.move(info, 4, 8)
var flagmode = false
var newgame, fb
fb = ui.button("Open", def () flagmode = !flagmode ui.text(fb, flagmode ? "Flag" : "Open") end)
ui.move(fb, W - 172, 0) ui.size(fb, 84, 34)
var nb = ui.button("New", def () newgame() end)
ui.move(nb, W - 84, 0) ui.size(nb, 80, 34)
var g = ui.grid(cols, rows, C, C)
ui.move(g, (W - cols * C) / 2, 42)
var NUMC = [0, 0x0a84ff, 0x30d158, 0xff453a, 0xbf5af2, 0xff9f0a, 0x64d2ff, 0xffffff, 0x8e8e93]
var mine = [], shown = [], flag = [], cnt = [], left = 0, over = false, first = true, t0 = 0, best = 0, cur = 0, down_t = 0
def show() ui.text(info, "Mines " + str(N) + "   Best " + (best > 0 ? str(best) + " s" : "-")) end
def draw(i)
  var x = i % cols, y = i / cols
  if shown[i]
    if mine[i] ui.cell(g, x, y, th.err, "*") else ui.cell(g, x, y, th.bg, cnt[i] > 0 ? str(cnt[i]) : "") end
  elif flag[i] ui.cell(g, x, y, th.warn, "F")
  else ui.cell(g, x, y, i == cur ? th.accent : th.surface) end
end
def around(i)
  var x = i % cols, y = i / cols, r = []
  for dy: -1..1 for dx: -1..1
    var ax = x + dx, ay = y + dy
    if (dx != 0 || dy != 0) && ax >= 0 && ay >= 0 && ax < cols && ay < rows r.push(ay * cols + ax) end
  end end
  return r
end
newgame = def ()
  mine = [] shown = [] flag = [] cnt = []
  for i: 0..cols * rows - 1 mine.push(false) shown.push(false) flag.push(false) cnt.push(0) end
  left = cols * rows - N over = false first = true
  for i: 0..cols * rows - 1 draw(i) end
  show()
end
def lay(safe)
  var n = 0, keep = around(safe)
  keep.push(safe)
  while n < N
    var i = ui.random(cols * rows)
    if !mine[i] && keep.find(i) == nil mine[i] = true n += 1 end
  end
  for i: 0..cols * rows - 1
    if mine[i]
      var x = i % cols, y = i / cols
      for dy: -1..1 for dx: -1..1
        var ax = x + dx, ay = y + dy
        if ax >= 0 && ay >= 0 && ax < cols && ay < rows cnt[ay * cols + ax] += 1 end
      end end
    end
  end
  t0 = ui.ticks()
end
def reveal(i)
  if over || shown[i] || flag[i] return end
  if first lay(i) first = false end
  if mine[i]
    over = true
    for j: 0..cols * rows - 1 if mine[j] shown[j] = true draw(j) end end
    ui.toast("A mine. New game?") return
  end
  var todo = [i]
  while todo.size() > 0
    var j = todo.pop()
    if shown[j] || flag[j] continue end
    shown[j] = true left -= 1 draw(j)
    if cnt[j] == 0 for k: around(j) if !shown[k] todo.push(k) end end end
  end
  if left == 0
    over = true
    var s = (ui.ticks() - t0) / 1000
    if best == 0 || s < best best = s ui.save(str(best)) end
    ui.toast("Cleared in " + str(s) + " s") show()
  end
end
def toggle(i) if !shown[i] && !over flag[i] = !flag[i] draw(i) end end
ui.on_touch(g, def (k, x, y)
  var i = (y / C) * cols + x / C
  if x / C >= cols || y / C >= rows return end
  if k == "down" down_t = ui.ticks() return end
  if k != "up" return end
  if flagmode || ui.ticks() - down_t > 450 toggle(i) else reveal(i) end
end)
ui.on_key(def (k)
  var o = cur, n = cols * rows
  if k == "up" || k == ";" cur = (cur - cols + n) % n
  elif k == "down" || k == "." cur = (cur + cols) % n
  elif k == "left" || k == "," cur = (cur - 1 + n) % n
  elif k == "right" || k == "/" cur = (cur + 1) % n
  elif k == "enter" || k == " " reveal(cur) return true
  elif k == "f" toggle(cur) return true
  else return false end
  draw(o) draw(cur) return true
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
newgame()
