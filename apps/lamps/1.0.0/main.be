# Lamps (CardputerOS store app, AGPL-3.0-or-later): switch every lamp off.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var S = (H - 48) / 5
if S > 44 S = 44 end
var info = ui.label("")
ui.move(info, 4, 8)
var newgame
var nb = ui.button("New", def () newgame() end)
ui.move(nb, W - 84, 0) ui.size(nb, 80, 34)
var g = ui.grid(5, 5, S, S)
ui.move(g, (W - 5 * S) / 2, 44)
var on = [], moves = 0, best = 0, cur = 12, done = false
def show() ui.text(info, "Moves " + str(moves) + "   Best " + (best > 0 ? str(best) : "-")) end
def draw(i) ui.cell(g, i % 5, i / 5, on[i] ? 0xffd60a : (i == cur ? th.border : th.surface)) end
def flip(i)
  var x = i % 5, y = i / 5
  for d: [[0,0],[1,0],[-1,0],[0,1],[0,-1]]
    var ax = x + d[0], ay = y + d[1]
    if ax >= 0 && ay >= 0 && ax < 5 && ay < 5 var j = ay * 5 + ax on[j] = !on[j] draw(j) end
  end
end
newgame = def ()
  on = [] for i: 0..24 on.push(false) end
  for i: 0..24 draw(i) end
  for k: 1..10 flip(ui.random(25)) end
  var any = false for v: on if v any = true end end
  if !any flip(12) end
  moves = 0 done = false show()
end
def press(i)
  if done return end
  flip(i) moves += 1
  var any = false for v: on if v any = true end end
  if !any
    done = true
    if best == 0 || moves < best best = moves ui.save(str(best)) end
    ui.toast("All off in " + str(moves) + " moves")
  end
  show()
end
ui.on_touch(g, def (k, x, y) if k == "up" && x / S < 5 && y / S < 5 press(y / S * 5 + x / S) end end)
ui.on_key(def (k)
  var o = cur
  if k == "up" || k == ";" cur = (cur + 20) % 25
  elif k == "down" || k == "." cur = (cur + 5) % 25
  elif k == "left" || k == "," cur = (cur + 24) % 25
  elif k == "right" || k == "/" cur = (cur + 1) % 25
  elif k == "enter" || k == " " press(cur) return true
  else return false end
  draw(o) draw(cur) return true
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
newgame()
