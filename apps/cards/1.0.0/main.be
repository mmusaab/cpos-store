# Flashcards (CardputerOS store app, AGPL-3.0-or-later). Decks are text files in the card's flashcards folder, one
# card a line: question | answer (a tab works too; lines starting with # are skipped). Progress is kept per deck.
import json
import string
var W = ui.width(), H = ui.height()
ui.layout("free")
var th = ui.theme()
var DIR = "flashcards", MAXTEXT = 8000, MAXCARDS = 150, HEX = "0123456789abcdef"
var SAMPLE = [["2 + 2 * 3", "8"], ["Square root of 144", "12"], ["7 * 8", "56"], ["Freezing point of water", "0 C (32 F)"],
              ["Days in a leap year", "366"], ["Sides of a hexagon", "6"], ["1 kilometre in metres", "1000"],
              ["Binary 1010 in decimal", "10"], ["Hours in a week", "168"], ["Prime after 7", "11"]]
var known = {}         # deck name -> hex string, a bit a card
var decks = []         # names of .txt files
var cards = [], deck = "", order = [], pos = 0, back = false, kb = [], studying = false
var title, card, face, info, againb, flipb, knowb, listb, rows = [], help
var show_list, study
def trim(t)
  var a = 0, b = size(t) - 1
  while a <= b && (t[a] == " " || t[a] == "\t" || t[a] == "\r") a += 1 end
  while b >= a && (t[b] == " " || t[b] == "\t" || t[b] == "\r") b -= 1 end
  return a > b ? "" : t[a .. b]
end
def parse(text)
  var out = []
  for line: string.split(text, "\n")
    if out.size() >= MAXCARDS break end
    var l = trim(line)
    if l == "" || l[0] == "#" continue end
    var i = string.find(l, "|")
    if i < 0 i = string.find(l, "\t") end
    if i > 0 && i < size(l) - 1
      var q = trim(l[0 .. i - 1]), a = trim(l[i + 1 .. size(l) - 1])
      if q != "" && a != "" out.push([q, a]) end
    end
  end
  return out
end
def bits_get()
  var h = known.find(deck, ""), r = []
  for i: 0..cards.size() - 1
    var c = i / 4 < size(h) ? string.find(HEX, h[i / 4]) : 0
    if c < 0 c = 0 end
    r.push((c >> (i % 4)) & 1 == 1)
  end
  return r
end
def bits_put()
  var h = "", n = (cards.size() + 3) / 4
  for c: 0..n - 1
    var v = 0
    for b: 0..3 var i = c * 4 + b if i < kb.size() && kb[i] v |= 1 << b end end
    h += HEX[v]
  end
  known[deck] = h
  var t = json.dump(known)
  while size(t) > 3000 && known.size() > 1   # too many decks: forget the others first
    for k: known.keys() if k != deck known.remove(k) break end end
    t = json.dump(known)
  end
  ui.save(t)
end
def count_known() var n = 0 for b: kb if b n += 1 end end return n end
def paint()
  if order.size() == 0
    ui.text(face, "All " + str(cards.size()) + " cards known.\nTap Again to study them once more.")
    ui.text(info, deck) ui.color(face, th.ok) return
  end
  var c = cards[order[pos]]
  ui.text(face, back ? c[1] : c[0]) ui.color(face, back ? th.accent : th.text)
  ui.text(info, deck + "   " + str(pos + 1) + " / " + str(order.size()) + " to go   known " + str(count_known()) +
                " of " + str(cards.size()))
  ui.text(flipb, back ? "Question" : "Answer")
end
def build_order()
  order = []
  for i: 0..cards.size() - 1 if !kb[i] order.push(i) end end
  for i: 0..order.size() - 1   # shuffle
    var j = i + ui.random(order.size() - i), t = order[i]
    order[i] = order[j] order[j] = t
  end
  pos = 0 back = false
end
def flip() if order.size() > 0 back = !back paint() end end
def mark(ok)
  if order.size() == 0
    for i: 0..kb.size() - 1 kb[i] = false end
    bits_put() build_order() paint() return
  end
  var i = order[pos]
  if ok
    kb[i] = true order.remove(pos) bits_put()
    if pos >= order.size() pos = 0 end
  else
    order.remove(pos)   # later in the queue, not next
    var at = pos + 3 < order.size() ? pos + 3 : order.size()
    order.insert(at, i)
    if pos >= order.size() pos = 0 end
  end
  back = false paint()
end
def study_mode(on)
  studying = on
  for o: [card, face, info, againb, flipb, knowb, listb] ui.show(o, on) end
  for r: rows ui.show(r, !on) end
  ui.show(title, !on) ui.show(help, !on)
end
study = def (name, text)
  deck = name cards = text == nil ? SAMPLE : parse(text)
  if cards.size() == 0 ui.toast("No cards: write question | answer lines") return end
  kb = bits_get() build_order() study_mode(true) paint()
end
def load_text(name)
  var path = DIR + "/" + name + ".txt", buf = ""
  var step
  step = def (off)
    ui.read(path, off, def (m, err)
      if m == nil ui.toast("Cannot read " + name + ": " + str(err)) return end
      buf += m["text"]
      if m["next"] < m["size"] && size(buf) < MAXTEXT step(m["next"]) else study(name, buf) end
    end)
  end
  step(0)
end
show_list = def ()
  for r: rows ui.delete(r) end
  rows = []
  study_mode(false)
  var names = ["Sample deck"] + decks, y = 40, rh = 36, cols = W >= 400 ? 2 : 1, cw = (W - (cols - 1) * 6) / cols
  var maxr = (H - 40 - 30) / (rh + 4) * cols
  for i: 0..names.size() - 1
    if i >= maxr break end
    var nm = names[i]
    var b = ui.button(nm, def () if nm == "Sample deck" study(nm, nil) else load_text(nm) end end)
    ui.move(b, (i % cols) * (cw + 6), y + (i / cols) * (rh + 4)) ui.size(b, cw, rh)
    rows.push(b)
  end
  if rows.size() > 0 ui.focus(rows[0]) end
end
title = ui.label("Flashcards") ui.font(title, "title") ui.move(title, 0, 4)
help = ui.label("Decks: .txt files in the card's flashcards folder, one card a line: question | answer")
ui.font(help, "small") ui.color(help, th.muted) ui.move(help, 0, H - 40) ui.size(help, W, 40)
card = ui.box(0, 30, W, H - 74, th.surface) ui.radius(card, 12)
face = ui.label("") ui.font(face, "title") ui.align(face, "center")
ui.move(face, 12, 30 + (H - 74) / 2 - 40) ui.size(face, W - 24, 80)
info = ui.label("") ui.font(info, "small") ui.color(info, th.muted) ui.move(info, 0, 6) ui.size(info, W - 90, 20)
listb = ui.button("Decks", def () show_list() end) ui.move(listb, W - 84, 0) ui.size(listb, 84, 26)
var bw = (W - 12) / 3
againb = ui.button("Again", def () mark(false) end) ui.move(againb, 0, H - 38) ui.size(againb, bw, 36)
flipb = ui.button("Answer", def () flip() end) ui.move(flipb, bw + 6, H - 38) ui.size(flipb, bw, 36)
knowb = ui.button("Known", def () mark(true) end) ui.move(knowb, 2 * bw + 12, H - 38) ui.size(knowb, bw, 36)
ui.bg(knowb, th.ok)
ui.on_touch(card, def (k, x, y) if k == "up" flip() end end)
ui.on_key(def (k)
  if !studying return false end
  if k == " " || k == "enter" flip()
  elif k == "left" || k == "," || k == "a" mark(false)
  elif k == "right" || k == "/" || k == "k" mark(true)
  else return false end
  return true
end)
ui.load(def (s)
  if s != nil var m = json.load(s) if isinstance(m, map) known = m end end
  ui.files(DIR, def (l, err, more)
    if l != nil
      for e: l
        var n = e["name"]
        if !e["dir"] && size(n) > 4 && string.tolower(n[size(n) - 4 .. size(n) - 1]) == ".txt" && decks.size() < 30
          decks.push(n[0 .. size(n) - 5])
        end
      end
    end
    show_list()
  end)
end)
study_mode(false)
