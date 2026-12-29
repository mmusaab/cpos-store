# Number Grid (CardputerOS store app, AGPL-3.0-or-later): each row, column and box holds every number once.
# Puzzles come from a shuffled valid pattern; any filling that keeps the rules wins (clashes show in red).
import json
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var SIZES = [[4, 2, 2], [6, 2, 3], [9, 3, 3]]       # n, box rows, box columns
var HOLES = [[6, 8, 10], [14, 18, 21], [38, 46, 53]] # empty cells by level
var LEVELS = ["Easy", "Medium", "Hard"]
var si = 2, lv = 0, n = 9, bh = 3, bw = 3
var given = [], val = [], notes = [], cur = 0, noting = false, t0 = 0, won = false, best = {}
var board = nil, pad = nil, C = 24, P = 30, info, nb, sb, lb, eb
var land = W > H
var put, eb_toggle   # written further down
def shuffled(k)
  var a = [] for i: 0..k - 1 a.push(i) end
  for i: 0..k - 1 var j = i + ui.random(k - i), t = a[i] a[i] = a[j] a[j] = t end
  return a
end
def boxof(i) var r = i / n, c = i % n return (r / bh) * (n / bw) + c / bw end
def clash(i)
  var v = val[i]
  if v == 0 return false end
  for j: 0..n * n - 1
    if j != i && val[j] == v && (j / n == i / n || j % n == i % n || boxof(j) == boxof(i)) return true end
  end
  return false
end
def note_text(i)
  var t = ""
  for d: 1..n if (notes[i] >> d) & 1 t += str(d) end end
  return size(t) > 3 ? t[0 .. 1] + "+" : t
end
def draw(i)
  var r = i / n, c = i % n, odd = ((r / bh) + (c / bw)) % 2 == 1
  var col, txt = ""
  if val[i] > 0
    txt = str(val[i])
    col = given[i] ? (odd ? 0x48484a : 0x3a3a3c) : (odd ? 0x0c4a94 : 0x0a3d7a)
    if !given[i] && clash(i) col = th.err end
  else
    col = odd ? 0x2c2c2e : 0x1c1c1e
    txt = note_text(i)
  end
  if i == cur col = th.accent end
  ui.cell(board, c, r, col, txt)
end
def redraw() for i: 0..n * n - 1 draw(i) end end
def status()
  var k = str(n) + "-" + str(lv), b = best.find(k, 0)
  ui.text(info, LEVELS[lv] + (b > 0 ? "   best " + str(b / 60) + ":" + (b % 60 < 10 ? "0" : "") + str(b % 60) : ""))
end
def layout()
  if board != nil ui.delete(board) end
  if pad != nil ui.delete(pad) end
  var top = 40
  if land
    C = (H - 2) / n
    var bx = 0, side = C * n
    board = ui.grid(n, n, C, C) ui.move(board, bx, (H - side) / 2)
    var rx = side + 8, rw = W - rx, pc = n == 9 ? 3 : n == 6 ? 3 : 2
    P = (rw - (pc - 1) * 4) / pc
    if P > 46 P = 46 end
    pad = ui.grid(pc, (n + pc - 1) / pc, P, P) ui.move(pad, rx, top + 36)
    ui.move(info, rx, 0) ui.size(info, rw, 20)
    var hw = (rw - 6) / 2
    ui.move(nb, rx, H - 74) ui.size(nb, hw, 34) ui.move(eb, rx + hw + 6, H - 74) ui.size(eb, hw, 34)
    ui.move(sb, rx, H - 36) ui.size(sb, hw, 34) ui.move(lb, rx + hw + 6, H - 36) ui.size(lb, hw, 34)
  else
    C = (W - 2) / n
    if C * n > H - 150 C = (H - 150) / n end
    var side = C * n
    board = ui.grid(n, n, C, C) ui.move(board, (W - side) / 2, 24)
    P = (W - 2) / n
    if P > 44 P = 44 end
    pad = ui.grid(n, 1, P, P) ui.move(pad, (W - P * n) / 2, side + 30)
    ui.move(info, 0, 0) ui.size(info, W, 20)
    var qw = (W - 18) / 4
    ui.move(nb, 0, H - 36) ui.size(nb, qw, 34) ui.move(eb, qw + 6, H - 36) ui.size(eb, qw, 34)
    ui.move(sb, 2 * qw + 12, H - 36) ui.size(sb, qw, 34) ui.move(lb, 3 * qw + 18, H - 36) ui.size(lb, qw, 34)
  end
  var pc2 = land ? (n == 9 ? 3 : n == 6 ? 3 : 2) : n
  for d: 1..n ui.cell(pad, (d - 1) % pc2, (d - 1) / pc2, th.surface, str(d)) end
  ui.on_touch(board, def (k, x, y)
    if k != "up" return end
    var c = x / C, r = y / C
    if c < n && r < n var o = cur cur = r * n + c draw(o) draw(cur) end
  end)
  ui.on_touch(pad, def (k, x, y)
    if k != "up" return end
    var d = (y / P) * pc2 + x / P + 1
    if d >= 1 && d <= n put(d) end
  end)
end
def newgame()
  var s = SIZES[si]
  n = s[0] bh = s[1] bw = s[2]
  layout()
  # a valid grid: the pattern, then rows within bands, bands, columns within stacks, stacks and digits shuffled
  var rows = [], cols = []
  for b: shuffled(n / bh) for r: shuffled(bh) rows.push(b * bh + r) end end
  for b: shuffled(n / bw) for c: shuffled(bw) cols.push(b * bw + c) end end
  var dig = shuffled(n)
  given = [] val = [] notes = []
  for r: 0..n - 1 for c: 0..n - 1
    var rr = rows[r], cc = cols[c]
    val.push(dig[(bw * (rr % bh) + rr / bh + cc) % n] + 1) given.push(true) notes.push(0)
  end end
  var holes = HOLES[si][lv], order = shuffled(n * n)
  for k: 0..holes - 1 var i = order[k] val[i] = 0 given[i] = false end
  cur = order[0] won = false t0 = ui.ticks()
  redraw() status()
end
put = def (d)
  if won || given[cur] return end
  if noting
    if val[cur] == 0 notes[cur] ^= 1 << d end
  else
    val[cur] = val[cur] == d ? 0 : d
    notes[cur] = 0
  end
  redraw()
  for i: 0..n * n - 1 if val[i] == 0 || clash(i) return end end
  won = true
  var s = (ui.ticks() - t0) / 1000 + 1, k = str(n) + "-" + str(lv)
  if best.find(k, 0) == 0 || s < best[k] best[k] = s ui.save(json.dump(best)) end
  status() ui.toast("Solved in " + str(s / 60) + ":" + (s % 60 < 10 ? "0" : "") + str(s % 60))
end
def erase() if !given[cur] && !won val[cur] = 0 notes[cur] = 0 redraw() end end
info = ui.label("") ui.font(info, "small") ui.color(info, th.muted)
nb = ui.button("New", def () newgame() end)
eb_toggle = def () noting = !noting ui.bg(eb, noting ? th.accent : th.surface) end
eb = ui.button("Notes", def () eb_toggle() end)
sb = ui.button("9x9", def () si = (si + 1) % 3 ui.text(sb, str(SIZES[si][0]) + "x" + str(SIZES[si][0])) newgame() end)
lb = ui.button("Easy", def () lv = (lv + 1) % 3 ui.text(lb, LEVELS[lv]) newgame() end)
ui.on_key(def (k)
  var o = cur, r = cur / n, c = cur % n
  if k == "up" || k == ";" r = (r + n - 1) % n
  elif k == "down" || k == "." r = (r + 1) % n
  elif k == "left" || k == "," c = (c + n - 1) % n
  elif k == "right" || k == "/" c = (c + 1) % n
  elif size(k) == 1 && k >= "1" && k <= "9" && int(k) <= n put(int(k)) return true
  elif k == "bksp" || k == "del" || k == "0" erase() return true
  elif k == "n" eb_toggle() return true
  else return false end
  cur = r * n + c draw(o) draw(cur) return true
end)
ui.load(def (s)
  if s != nil var m = json.load(s) if isinstance(m, map) best = m end end
  status()
end)
newgame()
