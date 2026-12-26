# Reader (CardputerOS store app, AGPL-3.0-or-later): text books of any size from the Cardputer's card, one page
# (at most 2 KB) in memory at a time. Places of eight books and the text size are kept in the app's data.
# Keys: right / down / space = next page; left / up / bksp = back; + and - = text size; c = contents; b = books.
import json
import string
var W = ui.width(), H = ui.height()
var th = ui.theme()
var FONTS = ["small", "body", "title"]
var st = {"font": 1, "books": []}
var path = nil, fsize = 0, start = 0, stop = 0, hist = [], page = nil, bar = nil, pct = nil, busy = false
var toc = [], view = ""
var books, browse, open_book, contents
var savet = nil
def save() try ui.save(json.dump(st)) except .. end end
def name_of(p) var k = string.split(p, "/") return k[k.size() - 1] end
def remember()
  var b = st["books"]
  for i: 0..b.size() - 1 if b[i][0] == path b.remove(i) break end end
  b.insert(0, [path, start, fsize])
  while b.size() > 8 b.pop() end
end
def save_later() if savet != nil ui.cancel(savet) end savet = ui.timer(2000, def () savet = nil save() end, false) end
def leave() if path != nil remember() save() end end
def show_page(off)
  if busy return end
  busy = true
  ui.read(path, off, def (m, err)
    busy = false
    if m == nil ui.toast("Cannot read: " + str(err)) return end
    fsize = m["size"] start = m["offset"]
    var n = ui.page(page, m["text"], H - 22)
    if n <= 0 n = size(m["text"]) end
    stop = start + n
    ui.text(pct, str(fsize > 0 ? stop * 100 / fsize : 100) + "%   " + name_of(path))
    ui.size(bar, fsize > 0 ? (W * stop / fsize) : W, 4)
    if savet != nil ui.cancel(savet) end
    savet = ui.timer(2000, def () savet = nil remember() save() end, false)
  end)
end
def next() if stop < fsize hist.push(start) if hist.size() > 48 hist.remove(0) end show_page(stop) end end
def back()
  if hist.size() > 0 show_page(hist.pop()) return end
  if start > 0 var b = start - (stop - start) show_page(b < 0 ? 0 : b) end
end
def jump(off) hist.push(start) show_page(off) end
def load_toc(done)
  toc = []
  var t = string.split(path, ".")
  if t.size() < 2 done() return end
  var tp = path[0 .. size(path) - size(t[t.size() - 1]) - 1] + "toc"
  ui.read(tp, 0, def (m, err)
    if m == nil || string.find(m["text"], "CPOS-TOC 1\n") != 0 done() return end
    for ln: string.split(m["text"], "\n")
      var tab = string.find(ln, "\t")
      if tab > 0 toc.push([int(ln[0 .. tab - 1]), ln[tab + 1 .. size(ln) - 1]]) end
      if toc.size() >= 60 break end
    end
    done()
  end)
end
def reading()
  view = "page" ui.clear() ui.layout("free")
  page = ui.label("")
  ui.move(page, 0, 0) ui.size(page, W, H - 22) ui.font(page, FONTS[st["font"]])
  ui.on_touch(page, def (k, x, y) if k == "up" if x < W / 3 back() else next() end end end)
  var track = ui.box(0, H - 6, W, 6, th.border)
  bar = ui.box(0, 0, 0, 4, th.accent, track)
  ui.on_touch(track, def (k, x, y) if k == "up" && fsize > 0 jump(fsize * x / W) end end)
  pct = ui.label("")
  ui.move(pct, 0, H - 22) ui.font(pct, "small") ui.color(pct, th.muted)
  ui.size(pct, W - 96, 16)
  if toc.size() > 0
    var cb = ui.button("Contents", def () contents(0) end)
    ui.move(cb, W - 92, H - 26) ui.size(cb, 92, 20) ui.font(cb, "small")
  end
end
open_book = def (p)
  leave()
  path = p hist = [] start = 0 fsize = 0
  for b: st["books"] if b[0] == p start = b[1] end end
  busy = true
  load_toc(def () busy = false reading() show_page(start) end)
end
contents = def (from)
  view = "toc" ui.clear() ui.layout("column")
  ui.button("Back to the page", def () reading() show_page(start) end)
  var last = from + 8 < toc.size() ? from + 8 : toc.size()
  for i: from..last - 1
    var off = toc[i][0], t = toc[i][1]
    if size(t) > 40 t = t[0 .. 39] end
    ui.button(t, def () reading() jump(off) end)
  end
  if last < toc.size() ui.button("More", def () contents(last) end) end
  if from > 0 ui.button("Earlier", def () contents(from < 8 ? 0 : from - 8) end) end
end
browse = def (dir, offset)
  view = "files" ui.clear() ui.layout("column")
  var h = ui.label("/" + dir) ui.color(h, th.muted)
  if dir != ""
    var up = string.split(dir, "/") up.pop()
    var u = up.concat("/")
    ui.button(".. up", def () browse(u, 0) end)
  end
  ui.files(dir, def (l, err, more)
    if l == nil ui.label("Cannot list: " + str(err)) return end
    var n = 0
    for e: l
      if n >= 12 break end
      var p = (dir == "" ? "" : dir + "/") + e["name"]
      if e["dir"] ui.button("[" + e["name"] + "]", def () browse(p, 0) end) n += 1
      else
        var lo = string.tolower(e["name"])
        if string.endswith(lo, ".txt") || string.endswith(lo, ".md") ui.button(e["name"], def () open_book(p) end) n += 1 end
      end
    end
    if more || l.size() > 12 ui.button("More", def () browse(dir, offset + (l.size() > 12 ? 12 : l.size())) end) end
    if n == 0 ui.label("No text files here.")  end
  end, offset)
end
books = def ()
  view = "books" ui.clear() ui.layout("column")
  ui.button("Browse the card", def () browse("", 0) end)
  for b: st["books"]
    var p = b[0], pc = b[2] > 0 ? b[1] * 100 / b[2] : 0
    ui.button(name_of(p) + "  " + str(pc) + "%", def () open_book(p) end)
  end
  if st["books"].size() == 0 var n = ui.label("Books you open are listed here. EPUB books: convert them with scripts/epub2txt.py first.") ui.size(n, W - 8, -1) end
end
ui.on_key(def (k)
  if view == "page"
    if k == "right" || k == "down" || k == " " || k == "/" || k == "." next() return true end
    if k == "left" || k == "up" || k == "bksp" || k == "," || k == ";" back() return true end
    if k == "+" || k == "=" || k == "-"
      var f = st["font"] + (k == "-" ? -1 : 1)
      if f >= 0 && f < FONTS.size() st["font"] = f ui.font(page, FONTS[f]) show_page(start) save_later() end
      return true
    end
    if k == "c" && toc.size() > 0 contents(0) return true end
    if k == "b" leave() books() return true end
  end
  return false
end)
ui.load(def (s)
  if s != nil
    var m = json.load(s)
    if isinstance(m, map) && isinstance(m.find("books"), list) st = m end
  end
  var a = ui.arg()
  if a != nil open_book(a) else books() end
end)
