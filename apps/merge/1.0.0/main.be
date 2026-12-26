# Merge (CardputerOS store app, AGPL-3.0-or-later): slide tiles, equal ones join and double.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var S = (H - 48) / 4
if S > 60 S = 60 end
var info = ui.label("")
ui.move(info, 4, 8)
var newgame
var nb = ui.button("New", def () newgame() end)
ui.move(nb, W - 84, 0) ui.size(nb, 80, 34)
var g = ui.grid(4, 4, S + 8, S)
ui.move(g, (W - 4 * (S + 8)) / 2, 44)
var COL = [0x3a3a3c, 0xeee4da, 0xede0c8, 0xf2b179, 0xf59563, 0xf67c5f, 0xf65e3b, 0xedcf72, 0xedcc61, 0xedc850, 0xedc53f, 0xedc22e]
var b = [], score = 0, best = 0, over = false, sx = 0, sy = 0
def show() ui.text(info, "Score " + str(score) + "   Best " + str(best)) end
def draw()
  for i: 0..15
    var v = b[i]
    ui.cell(g, i % 4, i / 4, COL[v < 12 ? v : 11], v > 0 ? str(1 << v) : "")
  end
end
def add()
  var e = [] for i: 0..15 if b[i] == 0 e.push(i) end end
  if e.size() > 0 b[e[ui.random(e.size())]] = ui.random(10) == 0 ? 2 : 1 end
end
def can_move()
  for i: 0..15
    if b[i] == 0 return true end
    if i % 4 < 3 && b[i] == b[i + 1] return true end
    if i < 12 && b[i] == b[i + 4] return true end
  end
  return false
end
# one line of 4 cells (indexes), towards the first
def slide(ix)
  var v = [] for i: ix if b[i] != 0 v.push(b[i]) end end
  var o = [], k = 0
  while k < v.size()
    if k + 1 < v.size() && v[k] == v[k + 1] o.push(v[k] + 1) score += 1 << (v[k] + 1) k += 2
    else o.push(v[k]) k += 1 end
  end
  while o.size() < 4 o.push(0) end
  var moved = false
  for j: 0..3 if b[ix[j]] != o[j] moved = true b[ix[j]] = o[j] end end
  return moved
end
def move(d)
  if over return end
  var moved = false
  for r: 0..3
    var ix = []
    for c: 0..3
      if d == 0 ix.push(r * 4 + c) elif d == 1 ix.push(r * 4 + 3 - c) elif d == 2 ix.push(c * 4 + r) else ix.push((3 - c) * 4 + r) end
    end
    if slide(ix) moved = true end
  end
  if !moved return end
  add() draw()
  if score > best best = score ui.save(str(best)) end
  if !can_move() over = true ui.toast("No moves left: " + str(score)) end
  show()
end
def newgame()
  b = [] for i: 0..15 b.push(0) end
  score = 0 over = false add() add() draw() show()
end
ui.on_key(def (k)
  if k == "left" || k == "," move(0) return true end
  if k == "right" || k == "/" move(1) return true end
  if k == "up" || k == ";" move(2) return true end
  if k == "down" || k == "." move(3) return true end
  return false
end)
ui.on_touch(g, def (k, x, y)
  if k == "down" sx = x sy = y return end
  if k != "up" return end
  var ax = x - sx, ay = y - sy
  if (ax < 0 ? -ax : ax) < 20 && (ay < 0 ? -ay : ay) < 20 return end
  if (ax < 0 ? -ax : ax) > (ay < 0 ? -ay : ay) move(ax < 0 ? 0 : 1) else move(ay < 0 ? 2 : 3) end
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
newgame()
