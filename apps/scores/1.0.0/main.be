# Scoreboard (CardputerOS store app, AGPL-3.0-or-later): 2 to 4 players, tap a panel for a point.
import json
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var COL = [0x0a84ff, 0xff453a, 0x30d158, 0xff9f0a]
var KEYS = ["1", "2", "3", "4"], DOWN = ["q", "w", "e", "r"]
var st = {"n": 2, "names": ["Player 1", "Player 2", "Player 3", "Player 4"], "scores": [0, 0, 0, 0]}
var fields = [], tags = [], pads = [], nums = [], minus = [], plus = [], savet = nil, nb, eb, place
var editing = false   # names are typed in fields only then: keys are hotkeys otherwise
def save_later()
  if savet != nil ui.cancel(savet) end
  savet = ui.timer(800, def ()
    savet = nil
    ui.save(json.dump(st))
  end, false)
end
def show(i) ui.text(nums[i], str(st["scores"][i])) end
def add(i, d)
  if i >= st["n"] return end
  st["scores"][i] += d show(i) save_later()
end
place = def ()
  var n = st["n"], gap = 6, pw = (W - (n - 1) * gap) / n
  for i: 0..3
    var on = i < n, x = i * (pw + gap)
    for o: [pads[i], nums[i], minus[i], plus[i]] ui.show(o, on) end
    ui.show(fields[i], on && editing) ui.show(tags[i], on && !editing)
    if on
      ui.move(fields[i], x, 40) ui.size(fields[i], pw, 34)
      ui.move(tags[i], x, 46) ui.size(tags[i], pw, 26) ui.text(tags[i], st["names"][i])
      ui.move(pads[i], x, 78) ui.size(pads[i], pw, H - 122)
      ui.move(nums[i], x, 78 + (H - 122) / 2 - 24) ui.size(nums[i], pw, 48)
      var bw = (pw - 6) / 2
      ui.move(minus[i], x, H - 38) ui.size(minus[i], bw, 36)
      ui.move(plus[i], x + bw + 6, H - 38) ui.size(plus[i], bw, 36)
      show(i)
    end
  end
  ui.text(nb, "Players: " + str(n))
end
var tw = (W - 12) / 3
nb = ui.button("Players: 2", def () st["n"] = st["n"] % 4 + 1 if st["n"] < 2 st["n"] = 2 end place() save_later() end)
ui.move(nb, 0, 0) ui.size(nb, tw, 34)
eb = ui.button("Names", def ()
  if editing
    for i: 0..3 var t = ui.text(fields[i]) if t != "" st["names"][i] = t end end
    save_later()
  else
    for i: 0..3 ui.text(fields[i], st["names"][i]) end
  end
  editing = !editing ui.text(eb, editing ? "Done" : "Names") place()
  if editing ui.focus(fields[0]) end
end)
ui.move(eb, tw + 6, 0) ui.size(eb, tw, 34)
var rb = ui.button("Reset", def ()
  for i: 0..3 st["scores"][i] = 0 end place() save_later() ui.toast("Scores reset")
end)
ui.move(rb, 2 * tw + 12, 0) ui.size(rb, tw, 34)
for i: 0..3
  var f = ui.field("Player " + str(i + 1)) fields.push(f)
  var tg = ui.label("") ui.align(tg, "center") tags.push(tg)
  var p = ui.box(0, 0, 10, 10, COL[i]) ui.radius(p, 10) pads.push(p)
  var l = ui.label("0") ui.font(l, "big") ui.align(l, "center") ui.color(l, 0xffffff) nums.push(l)
  ui.on_touch(p, def (k, x, y) if k == "up" add(i, 1) end end)
  minus.push(ui.button("-1", def () add(i, -1) end))
  plus.push(ui.button("+1", def () add(i, 1) end))
end
ui.on_key(def (k)
  if editing return false end   # the keys type the names
  var i = KEYS.find(k)
  if i != nil add(i, 1) return true end
  i = DOWN.find(k)
  if i != nil add(i, -1) return true end
  return false
end)
ui.load(def (s)
  if s != nil
    var m = json.load(s)
    if isinstance(m, map) && m.contains("n") && m.contains("names") && m.contains("scores")
      if m["n"] >= 2 && m["n"] <= 4 && m["names"].size() == 4 && m["scores"].size() == 4 st = m end
    end
  end
  place()
end)
place()
