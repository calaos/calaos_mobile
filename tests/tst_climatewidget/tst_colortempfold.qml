import QtQuick
import QtTest
import SharedComponents

//The colour temperature line of a dimmer, folded and unfolded, in the three
//languages and on a kiosk room column, a 360 and a 412 wide phone: no text may
//paint over another one or out of the line, and none may be cut.
//With COLORTEMP_SHOTS_DIR set every case is also written as an image.
TestCase {
    id: tc
    name: "ColorTempFold"
    when: windowShown
    visible: true
    width: 460
    height: 700

    readonly property string shotsDir: harness.env("COLORTEMP_SHOTS_DIR")
    //Width of a list item: the room list leaves it 10 less than the screen,
    //and the kiosk shows the room in 332 wide columns with 5 of margin.
    readonly property var screens: [
        { name: "kiosk", item: 312 },
        { name: "360", item: 350 },
        { name: "412", item: 402 }
    ]
    readonly property var langs: ["en", "fr", "de"]
    property int serial: 0

    Component {
        id: frameComponent
        Rectangle {
            color: "#1b1b1b"
            height: childrenRect.height + 40
        }
    }
    Component {
        id: dimmerComponent
        IOLightDimmer { y: 20 }
    }

    function cleanup() {
        harness.setLanguage("")
    }

    function dimmer(lang, width, kelvin) {
        verify(harness.setLanguage(lang === "en" ? "" : lang))
        var extra = { state: "80", color_temp_min: "2200", color_temp_max: "6500", color_mode: "temp",
                      id: "fold" + (++serial), name: "Lampe", gui_type: "light_dimmer", rw: "true",
                      hits: "0", io_style: "", unit: "", value_warning: "false" }
        if (kelvin > 0)
            extra.color_temp = String(kelvin)
        var frame = createTemporaryObject(frameComponent, tc, { width: width })
        verify(frame)
        var d = createTemporaryObject(dimmerComponent, frame, { modelData: harness.makeClimate(extra) })
        verify(d)
        waitForRendering(frame)
        return d
    }

    function foldOf(d) {
        for (var i = 0; i < d.children.length; i++)
            if (d.children[i].unfolded !== undefined)
                return d.children[i]
        return null
    }

    function shot(item, file) {
        if (shotsDir === "")
            return
        waitForRendering(item)
        wait(50)
        grabImage(item).save(shotsDir + "/" + file)
    }

    //What a Text paints, in the coordinates of ref: its content and not its
    //box, since a Text a layout squeezes keeps painting past its box.
    function ink(t, ref) {
        var dx = 0
        if (t.horizontalAlignment === Text.AlignRight)
            dx = t.width - t.contentWidth
        else if (t.horizontalAlignment === Text.AlignHCenter)
            dx = (t.width - t.contentWidth) / 2
        var dy = 0
        if (t.verticalAlignment === Text.AlignBottom)
            dy = t.height - t.contentHeight
        else if (t.verticalAlignment === Text.AlignVCenter)
            dy = (t.height - t.contentHeight) / 2
        var p = t.mapToItem(ref, dx, dy)
        return { x: p.x, y: p.y, w: t.contentWidth, h: t.contentHeight,
                 what: "'" + t.text + "'", cut: t.truncated, lines: t.lineCount }
    }

    function marks(item, ref, out) {
        if (!item.visible || item.opacity === 0)
            return out
        if (item.text !== undefined && item.contentWidth !== undefined) {
            if (item.text !== "")
                out.push(ink(item, ref))
        } else if (item.name !== undefined && item.size !== undefined) {
            var p = item.mapToItem(ref, 0, 0)
            out.push({ x: p.x, y: p.y, w: item.width, h: item.height, what: "icon " + item.name, cut: false })
        }
        for (var i = 0; i < item.children.length; i++)
            marks(item.children[i], ref, out)
        return out
    }

    function overlap(a, b) {
        return a.x + a.w - b.x > 0.5 && b.x + b.w - a.x > 0.5
            && a.y + a.h - b.y > 0.5 && b.y + b.h - a.y > 0.5
    }

    function where(r) {
        return r.what + " [" + Math.round(r.x) + ".." + Math.round(r.x + r.w) + " x "
            + Math.round(r.y) + ".." + Math.round(r.y + r.h) + "]"
    }

    //Empty when the fold is laid out properly, else what is wrong with it.
    function faults(fold) {
        var m = marks(fold, fold, [])
        var bad = []
        for (var i = 0; i < m.length; i++) {
            if (m[i].cut)
                bad.push("cut: " + where(m[i]))
            if (m[i].x < -0.5 || m[i].x + m[i].w > fold.width + 0.5
                    || m[i].y < -0.5 || m[i].y + m[i].h > fold.height + 0.5)
                bad.push("out of the " + fold.width + "x" + fold.height + " fold: " + where(m[i]))
            for (var j = i + 1; j < m.length; j++)
                if (overlap(m[i], m[j]))
                    bad.push(where(m[i]) + " over " + where(m[j]))
        }
        return bad
    }

    function texts(fold) {
        return marks(fold, fold, []).map(function(r) { return r.what })
    }

    function mark(fold, text) {
        var m = marks(fold, fold, [])
        for (var i = 0; i < m.length; i++)
            if (m[i].what === "'" + text + "'")
                return m[i]
        return null
    }

    function test_nothingOverlaps_data() {
        var rows = []
        for (var l = 0; l < langs.length; l++)
            for (var w = 0; w < screens.length; w++)
                for (var u = 0; u < 2; u++)
                    rows.push({ tag: langs[l] + "-" + screens[w].name + (u ? "-unfolded" : "-folded"),
                                lang: langs[l], width: screens[w].item, unfolded: u === 1 })
        return rows
    }

    function test_nothingOverlaps(data) {
        var d = dimmer(data.lang, data.width, 2703)
        var fold = foldOf(d)
        verify(fold)
        fold.unfolded = data.unfolded
        waitForRendering(d)
        shot(d.parent, "fold-" + data.tag + ".png")
        compare(faults(fold).join("; "), "")
        verify(fold.y + fold.height <= d.height + 0.5, "the item is as tall as its fold")
    }

    //Between the reference widths too: a larger system font or a narrower
    //column must wrap the line, never stack its texts.
    function test_nothingOverlapsAtAnyWidth_data() {
        return langs.map(function(l) { return { tag: l, lang: l } })
    }

    function test_nothingOverlapsAtAnyWidth(data) {
        var d = dimmer(data.lang, 460, 2703)
        var fold = foldOf(d)
        for (var u = 0; u < 2; u++) {
            fold.unfolded = u === 1
            for (var w = 460; w >= 240; w -= 10) {
                d.parent.width = w
                waitForRendering(d)
                compare(faults(fold).join("; "), "", "at " + w + (u ? " unfolded" : " folded"))
            }
        }
    }

    function test_unknownValueOverlapsNothing_data() {
        return langs.map(function(l) { return { tag: l, lang: l } })
    }

    function test_unknownValueOverlapsNothing(data) {
        var d = dimmer(data.lang, screens[0].item, 0)
        var fold = foldOf(d)
        verify(texts(fold).indexOf("'—'") >= 0, "the folded line shows a dash")
        compare(faults(fold).join("; "), "")
        fold.unfolded = true
        waitForRendering(d)
        shot(d.parent, "fold-" + data.tag + "-kiosk-unknown-unfolded.png")
        compare(faults(fold).join("; "), "")
    }

    function test_lineShowsNameValueAndButton_data() {
        return [
            { tag: "en", lang: "en", name: "Color temperature", button: "Adjust" },
            { tag: "fr", lang: "fr", name: "Température de couleur", button: "Régler" },
            { tag: "de", lang: "de", name: "Farbtemperatur", button: "Anpassen" }
        ]
    }

    //Name on one line with its value under it, the button on their right.
    function test_lineShowsNameValueAndButton(data) {
        for (var w = 0; w < screens.length; w++) {
            var fold = foldOf(dimmer(data.lang, screens[w].item, 2703))
            var seen = texts(fold).join(" ")
            var name = mark(fold, data.name)
            var value = mark(fold, "2703 K")
            var button = mark(fold, data.button)
            verify(name, "name among " + seen)
            verify(value, "value among " + seen)
            verify(button, "button among " + seen)
            compare(name.lines, 1, "the name keeps its line on " + screens[w].name)
            compare(Math.round(value.x), Math.round(name.x))
            verify(value.y >= name.y + name.h - 0.5, where(value) + " under " + where(name))
            verify(button.x >= Math.max(name.x + name.w, value.x + value.w),
                   where(button) + " right of " + where(name))
        }
    }

    function test_tapAnywhereOnTheLineToggles() {
        var d = dimmer("fr", screens[0].item, 2703)
        var fold = foldOf(d)
        compare(fold.unfolded, false)
        mouseClick(fold, 20, 22)
        compare(fold.unfolded, true)
        mouseClick(fold, fold.width - 20, 22)
        compare(fold.unfolded, false)
        mouseClick(fold, fold.width / 2, 22)
        compare(fold.unfolded, true)
        //a 44 dp target, whatever the size of the button drawn in it
        mouseClick(fold, fold.width - 20, 1)
        compare(fold.unfolded, false)
        mouseClick(fold, fold.width - 20, 43)
        compare(fold.unfolded, true)
    }

    function test_unfoldingSendsNothing() {
        var d = dimmer("fr", screens[0].item, 2703)
        var fold = foldOf(d)
        harness.clearSent()
        mouseClick(fold, fold.width - 20, 22)
        compare(fold.unfolded, true)
        compare(harness.sent().length, 0)
    }
}
