# Slide (CardputerOS store app, AGPL-3.0-or-later): put the tiles back in order.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var S = (H - 48) / 4
if S > 56 S = 56 end
var info = ui.label("")
ui.move(info, 4, 8)
var newgame
var nb = ui.button("New", def () newgame() end)
ui.move(nb, W - 84, 0) ui.size(nb, 80, 34)
var g = ui.grid(4, 4, S + 6, S)
ui.move(g, (W - 4 * (S + 6)) / 2, 44)
var b = [], gap = 15, moves = 0, best = 0, done = true
def show() ui.text(info, "Moves " + str(moves) + "   Best " + (best > 0 ? str(best) : "-")) end
def draw(i) if b[i] == 0 ui.cell(g, i % 4, i / 4, nil) else ui.cell(g, i % 4, i / 4, b[i] == i + 1 ? th.ok : th.accent, str(b[i])) end end
def swap(i) b[gap] = b[i] b[i] = 0 var o = gap gap = i draw(o) draw(i) end
def near(i)
  var dx = i % 4 - gap % 4, dy = i / 4 - gap / 4
  return (dx == 0 && (dy == 1 || dy == -1)) || (dy == 0 && (dx == 1 || dx == -1))
end
def solved() for i: 0..14 if b[i] != i + 1 return false end end return true end
newgame = def ()
  b = [] for i: 1..15 b.push(i) end b.push(0) gap = 15
  var last = -1
  for k: 1..200
    var c = [] for i: 0..15 if near(i) && i != last c.push(i) end end
    var i = c[ui.random(c.size())] last = gap
    b[gap] = b[i] b[i] = 0 gap = i
  end
  for i: 0..15 draw(i) end
  moves = 0 done = false show()
end
def move(i)
  if done || !near(i) return end
  swap(i) moves += 1
  if solved()
    done = true
    if best == 0 || moves < best best = moves ui.save(str(best)) end
    ui.toast("In order in " + str(moves) + " moves")
  end
  show()
end
ui.on_touch(g, def (k, x, y) if k == "up" && x / (S + 6) < 4 && y / S < 4 move(y / S * 4 + x / (S + 6)) end end)
ui.on_key(def (k)
  # the arrow moves the tile on that side of the gap into it
  var x = gap % 4, y = gap / 4
  if (k == "left" || k == ",") && x < 3 move(gap + 1) return true end
  if (k == "right" || k == "/") && x > 0 move(gap - 1) return true end
  if (k == "up" || k == ";") && y < 3 move(gap + 4) return true end
  if (k == "down" || k == ".") && y > 0 move(gap - 4) return true end
  return false
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
newgame()
