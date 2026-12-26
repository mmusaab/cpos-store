# Pairs (CardputerOS store app, AGPL-3.0-or-later): find the eight pairs.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var S = (H - 44) / 4
if S > 60 S = 60 end
var info = ui.label("")
ui.move(info, 4, 8)
var deal
var nb = ui.button("New", def () deal() end)
ui.move(nb, W - 84, 0) ui.size(nb, 80, 34)
var g = ui.grid(4, 4, S + 4, S)
ui.move(g, (W - 4 * (S + 4)) / 2, 42)
var SYM = ["A", "B", "C", "D", "E", "F", "G", "H"]
var COL = [0xff453a, 0xff9f0a, 0xffd60a, 0x30d158, 0x64d2ff, 0x0a84ff, 0xbf5af2, 0xff375f]
var card = [], st = [], first = -1, second = -1, moves = 0, found = 0, best = 0, cur = 0, wait = false
def show() ui.text(info, "Moves " + str(moves) + "   Best " + (best > 0 ? str(best) : "-")) end
def draw(i)
  var x = i % 4, y = i / 4
  if st[i] == 0 ui.cell(g, x, y, i == cur ? th.accent : th.surface, "")
  else ui.cell(g, x, y, COL[card[i]], SYM[card[i]]) end
end
def deal()
  card = [] st = []
  for i: 0..15 card.push(i / 2) st.push(0) end
  for i: 0..15 var j = ui.random(16) var t = card[i] card[i] = card[j] card[j] = t end
  first = -1 second = -1 moves = 0 found = 0 wait = false
  for i: 0..15 draw(i) end
  show()
end
def hide_two()
  st[first] = 0 st[second] = 0 draw(first) draw(second)
  first = -1 second = -1 wait = false
end
def pick(i)
  if wait || st[i] != 0 return end
  st[i] = 1 draw(i)
  if first < 0 first = i return end
  second = i moves += 1
  if card[first] == card[second]
    st[first] = 2 st[second] = 2 first = -1 second = -1 found += 1
    if found == 8
      if best == 0 || moves < best best = moves ui.save(str(best)) end
      ui.toast("All pairs in " + str(moves) + " moves")
    end
  else
    wait = true ui.timer(800, hide_two, false)
  end
  show()
end
ui.on_touch(g, def (k, x, y)
  if k == "up" var cx = x / (S + 4), cy = y / S if cx < 4 && cy < 4 pick(cy * 4 + cx) end end
end)
ui.on_key(def (k)
  var o = cur
  if k == "up" || k == ";" cur = (cur + 12) % 16
  elif k == "down" || k == "." cur = (cur + 4) % 16
  elif k == "left" || k == "," cur = (cur + 15) % 16
  elif k == "right" || k == "/" cur = (cur + 1) % 16
  elif k == "enter" || k == " " pick(cur) return true
  else return false end
  draw(o) draw(cur)
  return true
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
deal()
