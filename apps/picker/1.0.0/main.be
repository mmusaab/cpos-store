# Random Picker (CardputerOS store app, AGPL-3.0-or-later): up to 8 options in each of three lists; Spin runs a
# highlight around them that slows down and stops on one. Coin flips heads or tails.
import json
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var MAX = 8
var st = {"cur": 0, "lists": [["Pizza", "Noodles", "Salad", "Burger"], ["Yes", "No", "Maybe"], []]}
var cells = [], labs = [], fields = [], res, lb, eb, sb, cb
var editing = false, busy = false, hi = -1, place, spin, coin
var BW = W >= 400 ? (W - 130) / 2 : (W - 12) / 2, BH = 34, top = 4
def opts() return st["lists"][st["cur"]] end
def paint()
  var o = opts()
  for i: 0..MAX - 1
    var col = i == hi ? th.accent : (i < o.size() ? th.surface : 0x1c1c1e)
    ui.bg(cells[i], col)
    ui.text(labs[i], i < o.size() ? o[i] : "")
    ui.color(labs[i], i == hi ? 0x000000 : th.text)
  end
end
place = def ()
  var o = opts()
  for i: 0..MAX - 1
    var x = 4 + (i % 2) * (BW + 4), y = top + (i / 2) * (BH + 4)
    ui.move(cells[i], x, y) ui.size(cells[i], BW, BH)
    ui.move(fields[i], x, y) ui.size(fields[i], BW, BH)
    ui.show(fields[i], editing) ui.show(cells[i], !editing)
  end
  ui.text(lb, "List " + str(st["cur"] + 1))
  ui.text(eb, editing ? "Done" : "Edit")
  paint()
end
def edit()
  if busy return end
  var o = opts()
  if editing
    var l = []
    for f: fields var t = ui.text(f) if t != "" l.push(t) end end
    st["lists"][st["cur"]] = l
    ui.save(json.dump(st))
  else
    for i: 0..MAX - 1 ui.text(fields[i], i < o.size() ? o[i] : "") end
  end
  editing = !editing hi = -1 place()
  if editing ui.focus(fields[0]) end
end
def next_list()
  if busy || editing return end
  st["cur"] = (st["cur"] + 1) % 3 hi = -1 ui.text(res, "") place()
  ui.save(json.dump(st))
end
spin = def ()
  var o = opts()
  if busy || editing return end
  if o.size() < 2 ui.text(res, o.size() == 1 ? o[0] : "Add options with Edit") return end
  busy = true ui.text(res, "...")
  var steps = 14 + ui.random(o.size()) + o.size() * 2, k = 0, delay = 40
  if hi < 0 hi = 0 end
  var step
  step = def ()
    hi = (hi + 1) % o.size() k += 1 paint()
    if k >= steps
      busy = false ui.text(res, o[hi])
      return
    end
    delay = delay + (k > steps - 6 ? 60 : 8)
    ui.timer(delay, step, false)
  end
  ui.timer(delay, step, false)
end
coin = def ()
  if busy || editing return end
  busy = true hi = -1 paint()
  var k = 0, n = 8 + ui.random(2), side = ui.random(2)
  var flip
  flip = def ()
    k += 1
    ui.text(res, (k + side) % 2 == 0 ? "Heads" : "Tails")
    if k >= n busy = false return end
    ui.timer(60 + k * 25, flip, false)
  end
  flip()
end
for i: 0..MAX - 1
  var c = ui.box(0, 0, BW, BH, th.surface) ui.radius(c, 8)
  var l = ui.label("", c) ui.align(l, "center") ui.size(l, BW - 8, 20) ui.move(l, 4, (BH - 20) / 2)
  var f = ui.field("Option " + str(i + 1))
  cells.push(c) labs.push(l) fields.push(f)
end
var rows = (MAX / 2) * (BH + 4) + top
res = ui.label("") ui.font(res, "title") ui.align(res, "center")
var bx, by, bw, bh = 34
if W >= 400
  bx = W - 120 by = 4 bw = 116
  ui.move(res, 4, rows + 4) ui.size(res, W - 128, H - rows - 8)
else
  bx = 4 by = rows + 46 bw = (W - 20) / 4
  ui.move(res, 4, rows + 4) ui.size(res, W - 8, 38)
end
sb = ui.button("Spin", def () spin() end)
cb = ui.button("Coin", def () coin() end)
eb = ui.button("Edit", def () edit() end)
lb = ui.button("List 1", def () next_list() end)
var bs = [sb, cb, eb, lb]
for i: 0..3
  if W >= 400 ui.move(bs[i], bx, by + i * (bh + 6)) ui.size(bs[i], bw, bh)
  else ui.move(bs[i], bx + i * (bw + 4), by) ui.size(bs[i], bw, bh) end
end
ui.bg(sb, th.accent)
ui.on_key(def (k)
  if editing
    if k == "esc" edit() return true end
    return false   # the keys type the options
  end
  if k == " " || k == "enter" spin() return true end
  if k == "c" coin() return true end
  if k == "e" edit() return true end
  if k == "l" || k == "tab" next_list() return true end
  return false
end)
ui.load(def (s)
  if s != nil
    var m = json.load(s)
    if isinstance(m, map) && m.contains("lists") && m["lists"].size() == 3 st = m end
  end
  place()
end)
place()
