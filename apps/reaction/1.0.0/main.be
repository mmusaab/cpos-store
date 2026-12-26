# Reaction (CardputerOS store app, AGPL-3.0-or-later): wait for green, then tap or press Enter.
var th = ui.theme()
ui.layout("free")
var W = ui.width()
var H = ui.height()
var state = "idle"      # idle, wait, go
var t0 = 0
var best = nil
var tid = nil

var pad = ui.box(0, 0, W, H - 56, th.surface)
ui.radius(pad, 16)
var msg = ui.label("Tap Start, then wait for green.")
ui.font(msg, "title")
ui.size(msg, W - 32, -1)
ui.align(msg, "center")
ui.move(msg, 16, (H - 56) / 2 - 30)
var info = ui.label("")
ui.color(info, th.muted)
ui.move(info, 0, H - 40)

def show_best()
  ui.text(info, best == nil ? "No best time yet" : "Best: " + str(best) + " ms")
end

def go()
  tid = nil
  state = "go"
  t0 = ui.ticks()
  ui.bg(pad, th.ok)
  ui.text(msg, "NOW!")
end

def press()
  if state == "idle"
    state = "wait"
    ui.bg(pad, th.warn)
    ui.text(msg, "Wait for green...")
    tid = ui.timer(1200 + ui.random(2800), go, false)
  elif state == "wait"
    ui.cancel(tid)
    tid = nil
    state = "idle"
    ui.bg(pad, th.err)
    ui.text(msg, "Too soon! Tap Start to try again.")
  else
    var ms = ui.ticks() - t0
    state = "idle"
    ui.bg(pad, th.surface)
    if best == nil || ms < best
      best = ms
      ui.save(str(best))
      ui.text(msg, str(ms) + " ms - a new best!")
    else
      ui.text(msg, str(ms) + " ms")
    end
    show_best()
  end
end

var b = ui.button("Start / Tap", press)
ui.size(b, 160, 44)
ui.move(b, W - 160, H - 48)

ui.on_key(def (k)
  if k == "enter" || k == " " press() return true end
  return false
end)

ui.load(def (t)
  if t != nil best = int(t) end
  show_best()
end)
