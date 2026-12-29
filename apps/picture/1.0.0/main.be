# Picture Logic (CardputerOS store app, AGPL-3.0-or-later): the numbers beside each row and above each column are the
# runs of filled cells in it, in order. Any filling that matches every clue wins.
import json
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var PICS = [
  ["Heart", [".#.#.", "#####", "#####", ".###.", "..#.."]],
  ["House", ["..#..", ".###.", "#####", ".#.#.", ".###."]],
  ["Tree", ["...#...", "..###..", ".#####.", "..###..", ".#####.", "#######", "...#..."]],
  ["Boat", ["...#...", "...##..", "...###.", "...#...", "#######", ".#####.", "..###.."]],
  ["Star", ["...#...", "...#...", "#######", ".#####.", "..###..", ".##.##.", "##...##"]],
  ["Cup", [".#.#.#.", ".......", "######.", "#####.#", "######.", ".####..", "######."]],
  ["Smile", ["..######..", ".#......#.", "#..#..#..#", "#..#..#..#", "#........#", "#.#....#.#",
             "#..####..#", "#........#", ".#......#.", "..######.."]],
  ["Umbrella", ["....##....", "..######..", ".########.", "##########", "#..#..#..#", "....#.....",
                "....#.....", "....#.....", "....#..#..", ".....##..."]],
  ["Cat", ["#........#", "##......##", "###....###", "##########", "#.##..##.#", "#.##..##.#",
           "##########", "####..####", ".###..###.", "..######.."]]]
var n = 5, rowc = [], colc = [], cell = [], pic = -1, done = false, fill = true, cur = 0, solved = []
var board = nil, rg = nil, cg = nil, C = 20, mr = 1, mc = 1, info, mb, menu = [], ctl = [], down_t = 0
var show_menu, start
def runs(line)
  var r = [], k = 0
  for v: line if v k += 1 elif k > 0 r.push(k) k = 0 end end
  if k > 0 r.push(k) end
  return r.size() > 0 ? r : [0]
end
def row(i) var l = [] for c: 0..n - 1 l.push(cell[i * n + c] == 1) end return l end
def col(i) var l = [] for r: 0..n - 1 l.push(cell[r * n + i] == 1) end return l end
def same(a, b)
  if a.size() != b.size() return false end
  for i: 0..a.size() - 1 if a[i] != b[i] return false end end
  return true
end
def draw(i)
  var r = i / n, c = i % n, shade = ((r / 5) + (c / 5)) % 2 == 1 ? 0x26262a : 0x1c1c1e
  var col = cell[i] == 1 ? th.accent : shade
  if i == cur col = cell[i] == 1 ? 0x64d2ff : 0x3a3a5c end
  ui.cell(board, c, r, col, cell[i] == 2 ? "x" : "")
end
def clues()
  for r: 0..n - 1
    var ok = same(runs(row(r)), rowc[r]), cl = rowc[r], pad = mr - cl.size()
    for k: 0..mr - 1 ui.cell(rg, k, r, ok ? 0x1f3d26 : th.surface, k >= pad ? str(cl[k - pad]) : "") end
  end
  for c: 0..n - 1
    var ok = same(runs(col(c)), colc[c]), cl = colc[c], pad = mc - cl.size()
    for k: 0..mc - 1 ui.cell(cg, c, k, ok ? 0x1f3d26 : th.surface, k >= pad ? str(cl[k - pad]) : "") end
  end
end
def check()
  for r: 0..n - 1 if !same(runs(row(r)), rowc[r]) return end end
  for c: 0..n - 1 if !same(runs(col(c)), colc[c]) return end end
  done = true
  var name = pic >= 0 ? PICS[pic][0] : "Random"
  if pic >= 0 && solved.find(pic) == nil solved.push(pic) ui.save(json.dump(solved)) end
  for i: 0..n * n - 1 if cell[i] == 2 cell[i] = 0 draw(i) end end
  ui.toast(name + " solved")
end
def toggle(i, mark)
  if done return end
  var o = cur cur = i draw(o)
  if mark cell[i] = cell[i] == 2 ? 0 : 2 else cell[i] = cell[i] == 1 ? 0 : 1 end
  draw(i) clues() check()
end
def set_ctl(on)
  for b: ctl ui.show(b, on) end
  for b: menu ui.show(b, !on) end
  if board != nil ui.show(board, on) ui.show(rg, on) ui.show(cg, on) end
end
start = def (p, sz)
  pic = p done = false
  var img = []
  if p >= 0
    var rows = PICS[p][1] n = rows.size()
    for r: rows for k: 0..n - 1 img.push(r[k] == "#") end end
  else
    n = sz
    for k: 0..n * n - 1 img.push(ui.random(100) < 58) end
  end
  rowc = [] colc = [] cell = []
  for k: 0..n * n - 1 cell.push(0) end
  mr = 1 mc = 1
  for r: 0..n - 1 var l = [] for c: 0..n - 1 l.push(img[r * n + c]) end rowc.push(runs(l)) if rowc[r].size() > mr mr = rowc[r].size() end end
  for c: 0..n - 1 var l = [] for r: 0..n - 1 l.push(img[r * n + c]) end colc.push(runs(l)) if colc[c].size() > mc mc = colc[c].size() end end
  var aw = W - 96, ah = H - 4
  C = aw / (mr + n)
  if C > ah / (mc + n) C = ah / (mc + n) end
  if C > 34 C = 34 end
  for o: [board, rg, cg] if o != nil ui.delete(o) end end
  var x0 = (aw - C * (mr + n)) / 2, y0 = (ah - C * (mc + n)) / 2
  rg = ui.grid(mr, n, C, C) ui.move(rg, x0, y0 + mc * C)
  cg = ui.grid(n, mc, C, C) ui.move(cg, x0 + mr * C, y0)
  board = ui.grid(n, n, C, C) ui.move(board, x0 + mr * C, y0 + mc * C)
  ui.on_touch(board, def (k, x, y)
    if k == "down" down_t = ui.ticks() return end
    if k != "up" return end
    var c = x / C, r = y / C
    if c < n && r < n toggle(r * n + c, !fill || ui.ticks() - down_t > 450) end
  end)
  cur = 0
  for i: 0..n * n - 1 draw(i) end
  clues() set_ctl(true)
  ui.text(info, p >= 0 ? "Picture " + str(p + 1) : "Random " + str(n) + "x" + str(n))
end
show_menu = def ()
  set_ctl(false)
  for b: menu ui.delete(b) end
  menu = []
  var items = [], cols = W >= 400 ? 3 : 2, bw = (W - (cols - 1) * 6) / cols, bh = 32
  for i: 0..PICS.size() - 1 items.push([i, 0]) end
  items.push([-1, 5]) items.push([-1, 10])
  for k: 0..items.size() - 1
    var it = items[k], p = it[0], sz = it[1]
    var name = p >= 0 ? str(p + 1) + ". " + (solved.find(p) != nil ? PICS[p][0] : str(PICS[p][1].size()) + "x" + str(PICS[p][1].size())) : "Random " + str(sz) + "x" + str(sz)
    var b = ui.button(name, def () start(p, sz) end)
    ui.move(b, (k % cols) * (bw + 6), (k / cols) * (bh + 4)) ui.size(b, bw, bh)
    if p >= 0 && solved.find(p) != nil ui.bg(b, 0x1f3d26) end
    menu.push(b)
  end
  ui.focus(menu[0])
end
info = ui.label("") ui.font(info, "small") ui.color(info, th.muted) ui.move(info, W - 90, 0) ui.size(info, 90, 36)
mb = ui.button("Fill", def () fill = !fill ui.text(mb, fill ? "Fill" : "Mark x") end)
ui.move(mb, W - 90, H - 120) ui.size(mb, 90, 36)
var rb = ui.button("Clear", def () if !done for i: 0..n * n - 1 cell[i] = 0 draw(i) end clues() end end)
ui.move(rb, W - 90, H - 80) ui.size(rb, 90, 36)
var pb = ui.button("Pictures", def () show_menu() end)
ui.move(pb, W - 90, H - 40) ui.size(pb, 90, 36)
ctl = [info, mb, rb, pb]
ui.on_key(def (k)
  if board == nil || done && k != "enter" return false end
  var o = cur, r = cur / n, c = cur % n
  if k == "up" || k == ";" r = (r + n - 1) % n
  elif k == "down" || k == "." r = (r + 1) % n
  elif k == "left" || k == "," c = (c + n - 1) % n
  elif k == "right" || k == "/" c = (c + 1) % n
  elif k == " " || k == "enter" toggle(cur, false) return true
  elif k == "x" toggle(cur, true) return true
  else return false end
  cur = r * n + c draw(o) draw(cur) return true
end)
ui.load(def (s)
  if s != nil var m = json.load(s) if isinstance(m, list) solved = m end end
  show_menu()
end)
set_ctl(false)
