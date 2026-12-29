# Calculator (CardputerOS store app, AGPL-3.0-or-later). The maths is the display's own engine (ui.calc, double
# precision); this script is the keypad and the unit converter.
import json
import string
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var SIMPLE = [["C", nil], ["<", nil], ["%", "%"], ["/", "/"],
              ["7", "7"], ["8", "8"], ["9", "9"], ["*", "*"],
              ["4", "4"], ["5", "5"], ["6", "6"], ["-", "-"],
              ["1", "1"], ["2", "2"], ["3", "3"], ["+", "+"],
              ["0", "0"], [".", "."], ["ans", "ans"], ["=", nil]]
# Landscape: the simple keys in 5 columns of 4 rows, for bigger square keys in the low screen.
var WIDE = [["7", "7"], ["8", "8"], ["9", "9"], ["/", "/"], ["C", nil],
            ["4", "4"], ["5", "5"], ["6", "6"], ["*", "*"], ["<", nil],
            ["1", "1"], ["2", "2"], ["3", "3"], ["-", "-"], ["%", "%"],
            ["0", "0"], [".", "."], ["ans", "ans"], ["+", "+"], ["=", nil]]
var SCI = [["sin", "sin("], ["C", nil], ["(", "("], [")", ")"], ["<", nil], ["/", "/"],
           ["cos", "cos("], ["7", "7"], ["8", "8"], ["9", "9"], ["*", "*"], ["^", "^"],
           ["tan", "tan("], ["4", "4"], ["5", "5"], ["6", "6"], ["-", "-"], ["sqrt", "sqrt("],
           ["ln", "ln("], ["1", "1"], ["2", "2"], ["3", "3"], ["+", "+"], ["%", "%"],
           ["log", "log("], ["0", "0"], [".", "."], ["ans", "ans"], ["pi", "pi"], ["=", nil]]
var U = ui.units()
var st = {"sci": false, "ans": "0", "units": false, "u": [0, U[0][2], U[0][3]]}
var expr = "", shown = "", err = false, pad = nil, keys = SIMPLE, cols = 4, rows = 5, savet = nil
var modeb, unitb, catb, fromb, tob
var exl = ui.label("")
var res = ui.label("0")
ui.font(res, "big")
ui.align(exl, "right") ui.align(res, "right")
def save_later()
  if savet != nil ui.cancel(savet) end
  savet = ui.timer(1500, def () savet = nil ui.save(json.dump(st)) end, false)
end
def unit_names() var c = U[st["u"][0]] return [c[0], c[1][st["u"][1]], c[1][st["u"][2]]] end
def eval()
  if expr == "" ui.text(res, st["units"] ? "" : st["ans"] == "0" ? "0" : shown) ui.color(res, th.text) return nil end
  var r = st["units"] ? ui.convert(st["u"][0], st["u"][1], st["u"][2], expr, st["ans"]) : ui.calc(expr, st["ans"])
  return r
end
def preview()
  ui.text(exl, expr == "" ? " " : expr)
  var r = eval()
  if r == nil return end
  if r[0] == nil ui.text(res, "") return end
  ui.text(res, (st["units"] ? "" : "= ") + r[0] + (st["units"] ? " " + unit_names()[2] : "")) ui.color(res, th.muted)
end
def equals()
  if expr == "" return end
  var r = eval()
  if r == nil return end
  if r[0] == nil ui.text(res, r[1]) ui.color(res, th.err) return end
  st["ans"] = r[1] shown = r[0]
  ui.text(exl, expr + (st["units"] ? " " + unit_names()[1] : "") + " =")
  ui.text(res, r[0] + (st["units"] ? " " + unit_names()[2] : "")) ui.color(res, th.text)
  expr = "" save_later()
end
def cut(e) return size(e) > 1 ? e[0 .. size(e) - 2] : "" end
def press(i)
  var k = keys[i]
  if k[1] != nil
    if expr == "" && (k[1] == "+" || k[1] == "-" || k[1] == "*" || k[1] == "/" || k[1] == "^" || k[1] == "%") && !st["units"] expr = "ans" end
    expr += k[1] preview() return
  end
  if k[0] == "C" expr = "" ui.text(exl, " ") ui.text(res, "0") ui.color(res, th.text)
  elif k[0] == "<" expr = cut(expr) preview()
  else equals() end
end
def place(b, x, y, w) ui.move(b, x, y) ui.size(b, w, 34) end
# Landscape: the keypad fills the right side at full height (square keys, Sci a little wider), the buttons and the
# display are on the left. Portrait: buttons, display and keypad one under another.
def layout()
  var u = st["units"]
  ui.show(catb, u) ui.show(fromb, u) ui.show(tob, u) ui.show(modeb, !u)
  if pad != nil ui.delete(pad) end
  var land = W > H, sci = st["sci"] && !st["units"]
  keys = sci ? SCI : land ? WIDE : SIMPLE
  rows = land && !sci ? 4 : 5
  cols = keys.size() / rows
  var cw, ch, px, py
  if land
    ch = H / rows cw = (sci ? W * 2 / 3 : W * 3 / 5) / cols
    var most = sci ? ch * 6 / 5 : ch   # square; Sci a little wider (6 columns)
    if cw > most cw = most end
    px = W - cols * cw py = H - rows * ch
    var lw = px - 8, bw = (lw - 6) / 2
    place(unitb, 0, 0, bw) place(modeb, bw + 6, 0, bw) place(catb, bw + 6, 0, bw)
    place(fromb, 0, 40, bw) place(tob, bw + 6, 40, bw)
    ui.move(exl, 0, H - 96) ui.size(exl, lw, 22)
    ui.move(res, 0, H - 70) ui.size(res, lw, 60)
  else
    var top = 36, bw = (W - 18) / 4
    place(unitb, 0, 0, bw) place(modeb, bw + 6, 0, bw) place(catb, bw + 6, 0, bw)
    place(fromb, 2 * bw + 12, 0, bw) place(tob, 3 * bw + 18, 0, bw)
    ui.move(exl, 0, top) ui.size(exl, W, 22)
    ui.move(res, 0, top + 20) ui.size(res, W, 40)
    py = top + 62 cw = W / cols ch = (H - py) / rows
    px = (W - cols * cw) / 2
  end
  pad = ui.grid(cols, rows, cw, ch)
  ui.move(pad, px, py)
  for i: 0..keys.size() - 1
    var k = keys[i][0], ops = "+-*/^%=C<"
    var c = k == "=" ? th.accent : (size(k) == 1 && string.find(ops, k) >= 0 ? th.border : th.surface)
    ui.cell(pad, i % cols, i / cols, c, k)
  end
  ui.on_touch(pad, def (e, x, y)
    if e != "up" return end
    var cx = x / cw, cy = y / ch
    if cx < cols && cy < rows press(cy * cols + cx) end
  end)
  ui.text(modeb, st["sci"] ? "Simple" : "Sci")
  ui.text(unitb, st["units"] ? "Calc" : "Units")
  var n = unit_names()
  ui.text(catb, n[0]) ui.text(fromb, n[1]) ui.text(tob, "> " + n[2])
  preview()
end
unitb = ui.button("Units", def () st["units"] = !st["units"] expr = "" layout() save_later() end)
modeb = ui.button("Sci", def () st["sci"] = !st["sci"] layout() save_later() end)
def cycle(which)
  var u = st["u"], c = U[u[0]]
  if which == 0
    u[0] = (u[0] + 1) % U.size() c = U[u[0]] u[1] = c[2] u[2] = c[3]
  else u[which] = (u[which] + 1) % c[1].size() end
  layout() save_later()
end
catb = ui.button("", def () cycle(0) end)
fromb = ui.button("", def () cycle(1) end)
tob = ui.button("", def () cycle(2) end)
ui.on_key(def (k)
  if k == "enter" || k == "=" equals() return true end
  if k == "bksp" if size(expr) > 0 expr = cut(expr) preview() return true end return false end
  if k == "del" expr = "" preview() return true end
  if size(k) == 1 && k >= " " && k <= "~"
    if expr == "" && string.find("+-*/^%", k) >= 0 && !st["units"] expr = "ans" end
    expr += k preview() return true
  end
  return false
end)
ui.load(def (s)
  if s != nil
    var m = json.load(s)
    if isinstance(m, map)
      for k: ["sci", "ans", "units"] if m.contains(k) st[k] = m[k] end end
      var u = m.find("u")
      if isinstance(u, list) && u.size() == 3 && u[0] < U.size() && u[1] < U[u[0]][1].size() && u[2] < U[u[0]][1].size() st["u"] = u end
    end
  end
  layout()
end)
layout()
