# Noughts & Crosses (CardputerOS store app, AGPL-3.0-or-later): three in a row against the board.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var S = (H - 48) / 3
if S > 64 S = 64 end
var info = ui.label("")
ui.move(info, 4, 8)
var hard = false, cpu_first = false
var newgame, lv
lv = ui.button("Easy", def () hard = !hard ui.text(lv, hard ? "Hard" : "Easy") end)
ui.move(lv, W - 172, 0) ui.size(lv, 84, 34)
var nb = ui.button("New", def () newgame() end)
ui.move(nb, W - 84, 0) ui.size(nb, 80, 34)
var g = ui.grid(3, 3, S, S)
ui.move(g, (W - 3 * S) / 2, 44)
var b = [], done = false, cur = 4, w = 0, l = 0, d = 0
var LINES = [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]
def show() ui.text(info, "Won " + str(w) + "  Lost " + str(l) + "  Drawn " + str(d)) end
def draw(i)
  var t = b[i] == 1 ? "X" : b[i] == 2 ? "O" : ""
  var c = b[i] == 1 ? th.accent : b[i] == 2 ? th.warn : (i == cur ? th.border : th.surface)
  ui.cell(g, i % 3, i / 3, c, t)
end
def winner()
  for ln: LINES if b[ln[0]] != 0 && b[ln[0]] == b[ln[1]] && b[ln[1]] == b[ln[2]] return b[ln[0]] end end
  for v: b if v == 0 return 0 end end
  return 3
end
def finish(r)
  done = true
  if r == 1 w += 1 ui.toast("You win") elif r == 2 l += 1 ui.toast("The board wins") else d += 1 ui.toast("A draw") end
  ui.save(str(w) + " " + str(l) + " " + str(d))
  show()
end
def find(who)
  for ln: LINES
    var n = 0, e = -1
    for i: ln if b[i] == who n += 1 elif b[i] == 0 e = i end end
    if n == 2 && e >= 0 return e end
  end
  return -1
end
def cpu()
  var m = -1
  if hard
    m = find(2)
    if m < 0 m = find(1) end
    if m < 0 && b[4] == 0 m = 4 end
    if m < 0 && b[4] == 1
      for i: [0, 2, 6, 8] if b[i] == 0 m = i break end end
    end
    if m < 0
      for i: [1, 3, 5, 7, 0, 2, 6, 8] if b[i] == 0 m = i break end end
    end
  else
    var free = [] for i: 0..8 if b[i] == 0 free.push(i) end end
    m = free[ui.random(free.size())]
  end
  b[m] = 2 draw(m)
  var r = winner() if r != 0 finish(r) end
end
def play(i)
  if done || b[i] != 0 return end
  b[i] = 1 draw(i)
  var r = winner()
  if r != 0 finish(r) return end
  cpu()
end
def newgame()
  b = [0,0,0,0,0,0,0,0,0] done = false
  for i: 0..8 draw(i) end
  cpu_first = !cpu_first
  if cpu_first cpu() end
  show()
end
ui.on_touch(g, def (k, x, y) if k == "up" && x / S < 3 && y / S < 3 play(y / S * 3 + x / S) end end)
ui.on_key(def (k)
  var o = cur
  if k == "up" || k == ";" cur = (cur + 6) % 9
  elif k == "down" || k == "." cur = (cur + 3) % 9
  elif k == "left" || k == "," cur = (cur + 8) % 9
  elif k == "right" || k == "/" cur = (cur + 1) % 9
  elif k == "enter" || k == " " play(cur) return true
  else return false end
  draw(o) draw(cur) return true
end)
import string
ui.load(def (s)
  if s != nil var p = string.split(s, " ") if p.size() == 3 w = int(p[0]) l = int(p[1]) d = int(p[2]) end end
  show()
end)
newgame()
