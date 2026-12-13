import QtQuick
import QtTest
import SharedComponents
import "../../qml/mobile"

//The temperature controls against a real IOBase: what is shown while the
//handle is held, and the chips of a lamp whose echo is rounded through mired.
//With COLORTEMP_SHOTS_DIR set the states are also written as images.
TestCase {
    id: tc
    name: "ColorTempControl"
    when: windowShown
    visible: true
    width: 420
    height: 700

    readonly property string shotsDir: harness.env("COLORTEMP_SHOTS_DIR")

    function lamp(id, gui, extra) {
        var item = { id: id, name: "Lampe", gui_type: gui, state: "true", rw: "true",
                     hits: "0", io_style: "", unit: "", value_warning: "false" }
        for (var k in extra)
            item[k] = extra[k]
        return harness.makeClimate(item)
    }

    function ct(id, gui, kelvin, mode) {
        var extra = { color_temp_min: "2200", color_temp_max: "6500", color_mode: mode }
        if (kelvin > 0)
            extra.color_temp = String(kelvin)
        return lamp(id, gui, extra)
    }

    Component {
        id: frameComponent
        Rectangle {
            property alias content: holder.sourceComponent
            property alias item: holder.item
            color: "#1b1b1b"
            width: 420
            height: holder.item ? holder.item.height + 40 : 100
            Loader { id: holder; x: 16; y: 20; width: parent.width - 32 }
        }
    }

    Component {
        id: controlComponent
        ColorTempControl { }
    }
    Component {
        id: dimmerComponent
        IOLightDimmer { }
    }
    Component {
        id: rgbComponent
        IOLightRGB { }
    }
    Component {
        id: pickerComponent
        ColorPickerRGBView { width: 420; height: 700 }
    }

    function shot(item, file) {
        if (shotsDir === "")
            return
        waitForRendering(item)
        wait(50)
        grabImage(item).save(shotsDir + "/" + file)
    }

    function findRepeater(item) {
        if (item.model !== undefined && item.itemAt !== undefined && item.count !== undefined)
            return item
        for (var i = 0; i < item.children.length; i++) {
            var r = findRepeater(item.children[i])
            if (r)
                return r
        }
        return null
    }

    function chipsOn(control) {
        var on = []
        var rep = findRepeater(control)
        for (var i = 0; i < rep.count; i++)
            if (rep.itemAt(i).on)
                on.push(i)
        return on
    }

    function findSlider(item) {
        if (item.pressed !== undefined && item.from !== undefined && item.moved !== undefined)
            return item
        for (var i = 0; i < item.children.length; i++) {
            var r = findSlider(item.children[i])
            if (r)
                return r
        }
        return null
    }

    function kelvinTexts(item, out) {
        if (item.text !== undefined && item.visible && /^\d+ K$/.test(item.text))
            out.push(item.text)
        for (var i = 0; i < item.children.length; i++)
            kelvinTexts(item.children[i], out)
        return out
    }

    function frameOf(comp, props) {
        var f = createTemporaryObject(frameComponent, tc, { content: comp })
        verify(f)
        for (var k in props)
            f.item[k] = props[k]
        waitForRendering(f)
        return f
    }

    function test_warmEchoLightsWarmChip() {
        var f = frameOf(controlComponent, { modelData: ct("w", "light_dimmer", 2703, "temp") })
        compare(chipsOn(f.item).join(","), "0")
        shot(f, "ct-chip-warm-active.png")
    }

    function test_coldEchoLightsColdChip() {
        var f = frameOf(controlComponent, { modelData: ct("c", "light_dimmer", 6494, "temp") })
        compare(chipsOn(f.item).join(","), "2")
        shot(f, "ct-chip-cold-active.png")
    }

    function test_noChipOffTheTolerance() {
        var f = frameOf(controlComponent, { modelData: ct("o", "light_dimmer", 3300, "temp") })
        compare(chipsOn(f.item).length, 0)
    }

    function test_dragShowsTheValueAboutToBeSent() {
        var f = frameOf(controlComponent, { modelData: ct("d", "light_dimmer", 3000, "temp") })
        var slider = findSlider(f.item)
        verify(slider)
        harness.clearSent()
        var y = slider.height / 2
        mousePress(slider, slider.width * 0.5, y)
        mouseMove(slider, slider.width * 0.9, y)
        verify(slider.pressed)
        var texts = kelvinTexts(f.item, [])
        compare(texts.length, 1)
        var shown = parseInt(texts[0])
        verify(shown > 3000, "shown " + shown)
        verify(shown <= 6500)
        mouseRelease(slider, slider.width * 0.9, y)
        compare(harness.sent().length, 1)
        verify(harness.sent()[0].indexOf("set_ct " + shown) >= 0, harness.sent()[0] + " vs " + shown)
    }

    function test_dragOnUnknownValueShowsTheHandle() {
        var f = frameOf(controlComponent, { modelData: ct("u", "light_dimmer", 0, "temp") })
        compare(kelvinTexts(f.item, []).length, 0)
        var slider = findSlider(f.item)
        shot(f, "ct-unknown.png")
        mousePress(slider, slider.width * 0.5, slider.height / 2)
        mouseMove(slider, slider.width * 0.7, slider.height / 2)
        compare(kelvinTexts(f.item, []).length, 1)
        mouseRelease(slider, slider.width * 0.7, slider.height / 2)
    }

    function test_shotsDimmer() {
        if (shotsDir === "")
            skip("no COLORTEMP_SHOTS_DIR")
        var f = frameOf(dimmerComponent, { modelData: ct("sd", "light_dimmer", 2703, "temp") })
        shot(f, "dimmer-folded.png")
        var fold = null
        for (var i = 0; i < f.item.children.length; i++)
            if (f.item.children[i].unfolded !== undefined)
                fold = f.item.children[i]
        verify(fold)
        fold.unfolded = true
        waitForRendering(f)
        shot(f, "dimmer-unfolded-warm-chip.png")

        shot(frameOf(dimmerComponent, { modelData: lamp("sp", "light_dimmer", {}) }), "dimmer-without-ct.png")
    }

    function test_shotsRgb() {
        if (shotsDir === "")
            skip("no COLORTEMP_SHOTS_DIR")
        shot(frameOf(rgbComponent, { modelData: ct("rc", "light_rgb", 0, "color") }), "rgb-item-color-mode.png")
        shot(frameOf(rgbComponent, { modelData: ct("rw", "light_rgb", 3200, "temp") }), "rgb-item-white-mode.png")
    }

    function test_shotsPicker() {
        if (shotsDir === "")
            skip("no COLORTEMP_SHOTS_DIR")
        var pc = createTemporaryObject(pickerComponent, tc, { itemColor: ct("pc", "light_rgb", 0, "color") })
        verify(pc)
        waitForRendering(pc)
        shot(pc, "rgb-picker-color-mode.png")
        pc.destroy()
        wait(50)
        var pw = createTemporaryObject(pickerComponent, tc, { itemColor: ct("pw", "light_rgb", 3200, "temp") })
        verify(pw)
        waitForRendering(pw)
        shot(pw, "rgb-picker-white-mode.png")
    }
}
