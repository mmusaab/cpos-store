# Echo (CardputerOS store app, AGPL-3.0-or-later): repeat a growing colour sequence.
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var S = (H - 48) / 2
if S > 90 S = 90 end
var info = ui.label("")
ui.move(info, 4, 8)
var start
var nb = ui.button("Start", def () start() end)
ui.move(nb, W - 84, 0) ui.size(nb, 80, 34)
var g = ui.grid(2, 2, S + 30, S)
ui.move(g, (W - 2 * (S + 30)) / 2, 44)
var DIM = [0x7a1e1a, 0x1a5a2a, 0x1a3a7a, 0x7a6a12], LIT = [0xff453a, 0x30d158, 0x0a84ff, 0xffd60a]
var seq = [], pos = 0, best = 0, listen = false, k = 0, t = nil
def show() ui.text(info, "Length " + str(seq.size()) + "   Best " + str(best)) end
def pad(i, lit) ui.cell(g, i % 2, i / 2, lit ? LIT[i] : DIM[i], str(i + 1)) ui.led(lit ? LIT[i] : nil) end
for i: 0..3 pad(i, false) end
var play
def step()
  # even k: light seq[k/2]; odd k: dark
  if k / 2 >= seq.size() t = nil listen = true pos = 0 ui.text(info, "Your turn: " + str(seq.size())) return end
  pad(seq[k / 2], k % 2 == 0)
  k += 1
  t = ui.timer(k % 2 == 1 ? 450 : 200, step, false)
end
play = def () listen = false k = 0 t = ui.timer(500, step, false) end
start = def () seq = [ui.random(4)] show() play() end
def hit(i)
  if !listen return end
  pad(i, true) ui.timer(180, def () pad(i, false) end, false)
  if seq[pos] != i
    listen = false
    var n = seq.size() - 1
    if n > best best = n ui.save(str(best)) end
    ui.toast("Wrong pad: you repeated " + str(n)) show() return
  end
  pos += 1
  if pos == seq.size() seq.push(ui.random(4)) show() listen = false ui.timer(600, play, false) end
end
ui.on_touch(g, def (e, x, y) if e == "down" && x / (S + 30) < 2 && y / S < 2 hit(y / S * 2 + x / (S + 30)) end end)
ui.on_key(def (key)
  if key == "1" || key == "2" || key == "3" || key == "4" hit(int(key) - 1) return true end
  if key == "enter" || key == " " if !listen && t == nil start() end return true end
  return false
end)
ui.load(def (s) if s != nil best = int(s) end show() end)
show()
