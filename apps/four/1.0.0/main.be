# Four in a Row (CardputerOS store app, AGPL-3.0-or-later): four discs in a line against the board.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var S = (H - 48) / 6
if S > 40 S = 40 end
var info = ui.label("")
ui.move(info, 4, 8)
var hard = true
var newgame, lv
lv = ui.button("Hard", def () hard = !hard ui.text(lv, hard ? "Hard" : "Easy") end)
ui.move(lv, W - 172, 0) ui.size(lv, 84, 34)
var nb = ui.button("New", def () newgame() end)
ui.move(nb, W - 84, 0) ui.size(nb, 80, 34)
var g = ui.grid(7, 6, S, S)
ui.move(g, (W - 7 * S) / 2, 44)
ui.bg(g, 0x1c3d8c)
var b = [], over = false, col = 3, w = 0, l = 0, busy = false
def show() ui.text(info, "Won " + str(w) + "  Lost " + str(l) + "   Column " + str(col + 1)) end
def draw(i) var v = b[i] ui.cell(g, i % 7, i / 7, v == 1 ? 0xffd60a : v == 2 ? 0xff453a : 0x10204a) end
def row_of(c) var r = 5 while r >= 0 && b[r * 7 + c] != 0 r -= 1 end return r end
def line(i, who)
  var x = i % 7, y = i / 7
  for d: [[1,0],[0,1],[1,1],[1,-1]]
    var n = 1
    for sgn: [1, -1]
      var ax = x + d[0] * sgn, ay = y + d[1] * sgn
      while ax >= 0 && ay >= 0 && ax < 7 && ay < 6 && b[ay * 7 + ax] == who n += 1 ax += d[0] * sgn ay += d[1] * sgn end
    end
    if n >= 4 return true end
  end
  return false
end
def wins(c, who)
  var r = row_of(c) if r < 0 return false end
  var i = r * 7 + c b[i] = who var v = line(i, who) b[i] = 0 return v
end
def full() for c: 0..6 if row_of(c) >= 0 return false end end return true end
def finish(m) over = true if m == 1 w += 1 ui.toast("You win") elif m == 2 l += 1 ui.toast("The board wins") else ui.toast("A draw") end ui.save(str(w) + " " + str(l)) show() end
def drop(c, who)
  var r = row_of(c) var i = r * 7 + c b[i] = who draw(i)
  if line(i, who) finish(who) return true end
  if full() finish(0) return true end
  return false
end
def cpu()
  busy = false
  if over return end
  var ok = [] for c: 0..6 if row_of(c) >= 0 ok.push(c) end end
  var m = -1
  if hard
    for c: ok if wins(c, 2) m = c break end end
    if m < 0 for c: ok if wins(c, 1) m = c break end end end
    if m < 0
      var safe = []
      for c: ok
        var r = row_of(c) b[r * 7 + c] = 2
        var bad = r > 0 && wins(c, 1)
        b[r * 7 + c] = 0
        if !bad safe.push(c) end
      end
      if safe.size() == 0 safe = ok end
      var bestc = safe[0]
      for c: safe if (c - 3 < 0 ? 3 - c : c - 3) < (bestc - 3 < 0 ? 3 - bestc : bestc - 3) || ((c - 3 < 0 ? 3 - c : c - 3) == (bestc - 3 < 0 ? 3 - bestc : bestc - 3) && ui.random(2) == 0) bestc = c end end
      m = bestc
    end
  else m = ok[ui.random(ok.size())] end
  drop(m, 2)
end
def play(c)
  if over || busy || row_of(c) < 0 return end
  if drop(c, 1) return end
  busy = true ui.timer(350, cpu, false)
end
newgame = def () b = [] for i: 0..41 b.push(0) end over = false busy = false for i: 0..41 draw(i) end show() end
ui.on_touch(g, def (k, x, y) if k == "up" && x / S < 7 play(x / S) end end)
ui.on_key(def (k)
  if k == "left" || k == "," col = (col + 6) % 7 show() return true end
  if k == "right" || k == "/" col = (col + 1) % 7 show() return true end
  if k == "enter" || k == " " || k == "down" || k == "." play(col) return true end
  if k >= "1" && k <= "7" && size(k) == 1 play(int(k) - 1) return true end
  return false
end)
import string
ui.load(def (s)
  if s != nil var p = string.split(s, " ") if p.size() == 2 w = int(p[0]) l = int(p[1]) end end
  show()
end)
newgame()
