# Tally (CardputerOS store app, AGPL-3.0-or-later): a counter kept on the Cardputer's card.
var count = 0
var save_t = nil

var big = ui.label("...")
ui.font(big, "big")
ui.align(big, "center")
var note = ui.label("Enter adds one, Backspace takes one away.")
ui.font(note, "small")
ui.align(note, "center")
ui.color(note, ui.theme().muted)

def show() ui.text(big, str(count)) end

def save_now()
  save_t = nil
  ui.save(str(count), def (err)
    if err != nil ui.toast("Not saved: " + err) end
  end)
end

def change(d)
  count = count + d
  if count < 0 count = 0 end
  show()
  if save_t != nil ui.cancel(save_t) end
  save_t = ui.timer(800, save_now, false)    # one save after the taps stop
end

var row = ui.group()
ui.size(ui.button("-1", def () change(-1) end, row), 90, 48)
ui.size(ui.button("+1", def () change(1) end, row), 140, 48)
ui.size(ui.button("Reset", def () change(-count) end, row), 90, 48)

ui.on_key(def (k)
  if k == "enter" || k == " " || k == "+" || k == "=" change(1) return true end
  if k == "bksp" || k == "-" change(-1) return true end
  return false
end)

ui.load(def (t)
  if t != nil count = int(t) end
  show()
end)
