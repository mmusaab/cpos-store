# Dice (CardputerOS store app, AGPL-3.0-or-later): roll one to four dice.
var th = ui.theme()
ui.layout("free")
var W = ui.width()
var H = ui.height()
var n = 2
var vals = [1, 1, 1, 1]
var shapes = []
var spins = 0
var tid = nil

# where the pips go on a 3 x 3 grid, for each face
var PIPS = [[], [[1, 1]], [[0, 0], [2, 2]], [[0, 0], [1, 1], [2, 2]],
            [[0, 0], [2, 0], [0, 2], [2, 2]], [[0, 0], [2, 0], [1, 1], [0, 2], [2, 2]],
            [[0, 0], [2, 0], [0, 1], [2, 1], [0, 2], [2, 2]]]

var total = ui.label("")
ui.font(total, "title")
ui.move(total, 0, 0)

def draw()
  for s: shapes ui.delete(s) end
  shapes = []
  var side = 80
  var gap = 16
  var x0 = (W - (n * side + (n - 1) * gap)) / 2
  var y0 = (H - side) / 2 - 8
  var sum = 0
  for i: 0 .. n - 1
    var x = x0 + i * (side + gap)
    var d = ui.box(x, y0, side, side, th.text)
    ui.radius(d, 14)
    shapes.push(d)
    for p: PIPS[vals[i]]
      var pip = ui.box(x + 12 + p[0] * 21, y0 + 12 + p[1] * 21, 14, 14, th.bg)
      ui.radius(pip, 7)
      shapes.push(pip)
    end
    sum += vals[i]
  end
  ui.text(total, str(n) + (n == 1 ? " die" : " dice") + "    total " + str(sum))
end

def spin()
  for i: 0 .. n - 1 vals[i] = ui.random(6) + 1 end
  draw()
  spins -= 1
  if spins <= 0
    ui.cancel(tid)
    tid = nil
  end
end

def roll()
  if tid != nil return end
  spins = 7
  tid = ui.timer(70, spin)
end

def more(d)
  if tid != nil return end
  n = n + d
  if n < 1 n = 1 end
  if n > 4 n = 4 end
  draw()
end

var minus = ui.button(" - ", def () more(-1) end)
var plus = ui.button(" + ", def () more(1) end)
var go = ui.button("Roll", roll)
ui.move(minus, 0, H - 44)
ui.move(plus, 64, H - 44)
ui.move(go, W - 96, H - 44)
ui.size(go, 96, 44)
ui.size(minus, 56, 44)
ui.size(plus, 56, 44)

ui.on_key(def (k)
  if k == "enter" || k == " " roll() return true end
  if k == "up" || k == "right" || k == "+" || k == "=" more(1) return true end
  if k == "down" || k == "left" || k == "-" more(-1) return true end
  return false
end)

draw()
