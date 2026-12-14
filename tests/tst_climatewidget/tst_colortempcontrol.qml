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

    function drag(f, from, to) {
        var slider = findSlider(f.item)
        mousePress(slider, slider.width * from, slider.height / 2)
        mouseMove(slider, slider.width * to, slider.height / 2)
        mouseRelease(slider, slider.width * to, slider.height / 2)
        return slider
    }

    function echo(f, kelvin) {
        harness.pushOutput(f.item.modelData.ioId, "color_temp", String(kelvin))
    }

    function test_releaseHoldsTheValueUntilTheEcho() {
        var f = frameOf(controlComponent, { modelData: ct("h", "light_dimmer", 3000, "temp") })
        var slider = drag(f, 0.5, 0.9)
        var released = Math.round(slider.value)
        verify(released > 4000)
        compare(kelvinTexts(f.item, [])[0], released + " K")
        compare(Math.round(slider.value), released)
        compare(f.item.currentK, 3000)
        compare(chipsOn(f.item).length, 0)
        //an echo within 1 % releases the hold and the server value shows
        echo(f, released + 20)
        compare(f.item.pendingK, 0)
        compare(kelvinTexts(f.item, [])[0], (released + 20) + " K")
    }

    function test_releaseWithoutEchoFallsBackToTheServerValue() {
        var f = frameOf(controlComponent, { modelData: ct("t", "light_dimmer", 3000, "temp") })
        var slider = drag(f, 0.5, 0.9)
        verify(f.item.pendingK > 4000)
        tryCompare(f.item, "pendingK", 0, 5000)
        compare(kelvinTexts(f.item, [])[0], "3000 K")
        compare(Math.round(slider.value), 3000)
    }

    function test_echoFarFromTheReleaseKeepsTheHold() {
        var f = frameOf(controlComponent, { modelData: ct("e", "light_dimmer", 3000, "temp") })
        drag(f, 0.5, 0.9)
        var held = f.item.pendingK
        echo(f, 2600)
        compare(f.item.pendingK, held)
        compare(chipsOn(f.item).length, 0)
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

    function test_refusedSetCtBringsTheHandleBackAtOnce() {
        var f = frameOf(controlComponent, { modelData: ct("r", "light_dimmer", 3000, "temp") })
        harness.clearSent()
        var slider = drag(f, 0.5, 0.9)
        verify(f.item.pendingK > 4000)
        var seq = harness.seqs()[0]
        verify(seq > 0, "set_ct must be numbered")
        //the answer of another command does not release the hold
        harness.pushAnswer(f.item.modelData.ioId, seq + 1, false)
        verify(f.item.pendingK > 4000)
        harness.pushAnswer(f.item.modelData.ioId, seq, false)
        compare(f.item.pendingK, 0)
        compare(Math.round(slider.value), 3000)
        compare(kelvinTexts(f.item, [])[0], "3000 K")
    }

    function test_acceptedSetCtKeepsTheHold() {
        var f = frameOf(controlComponent, { modelData: ct("a", "light_dimmer", 3000, "temp") })
        harness.clearSent()
        drag(f, 0.5, 0.9)
        var held = f.item.pendingK
        harness.pushAnswer(f.item.modelData.ioId, harness.seqs()[0], true)
        compare(f.item.pendingK, held)
    }

    function test_handleStaysAfterReleaseOnUnknownValue() {
        var f = frameOf(controlComponent, { modelData: ct("uh", "light_dimmer", 0, "temp") })
        var slider = drag(f, 0.5, 0.7)
        verify(f.item.pendingK > 0)
        verify(slider.handle.visible)
        compare(kelvinTexts(f.item, []).length, 1)
    }

    function findText(item, str) {
        if (item.text === str)
            return item
        for (var i = 0; i < item.children.length; i++) {
            var r = findText(item.children[i], str)
            if (r)
                return r
        }
        return null
    }

    //On a light background the captions and the inactive chips must follow
    //textColor instead of the fixed muted grey.
    function test_secondaryTextFollowsTextColor() {
        var f = frameOf(controlComponent, { modelData: ct("tc", "light_dimmer", 3300, "temp"),
                                            textColor: "#202020" })
        var cap = findText(f.item, "Warm 2200")
        verify(cap)
        verify(cap.color.r < 0.3, "caption r=" + cap.color.r)
        var chip = findText(f.item, "Warm 2700 K")
        verify(chip)
        verify(chip.color.r < 0.3, "chip r=" + chip.color.r)
    }

    //Bounds 2700-2720 put the Warm and Max chips within 1 % of each other.
    function test_oneChipLitOnCloseBounds() {
        var f = frameOf(controlComponent, { modelData: bounded("cb", 2700, 2720, 2710) })
        compare(chipsOn(f.item).length, 1)
    }

    function test_railCaptionsHaveNoKelvinUnit() {
        var f = frameOf(controlComponent, { modelData: ct("cap", "light_dimmer", 3300, "temp") })
        verify(findText(f.item, "Warm 2200"))
        verify(findText(f.item, "Cold 6500"))
        verify(!findText(f.item, "Warm 2200 K"))
        verify(findText(f.item, "Cold 6500 K"))
        //the chips keep their unit (the cold chip sits on the upper bound)
        verify(findText(f.item, "Warm 2700 K"))
    }

    function test_shotsDimmer() {
        if (shotsDir === "")
            skip("no COLORTEMP_SHOTS_DIR")
        var f = frameOf(dimmerComponent, { modelData: lamp("sd", "light_dimmer",
            { state: "80", color_temp_min: "2200", color_temp_max: "6500", color_mode: "temp", color_temp: "2703" }) })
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

        var off = frameOf(dimmerComponent, { modelData: lamp("so", "light_dimmer",
            { state: "0", color_temp_min: "2200", color_temp_max: "6500", color_mode: "temp", color_temp: "2703" }) })
        for (var j = 0; j < off.item.children.length; j++)
            if (off.item.children[j].unfolded !== undefined)
                off.item.children[j].unfolded = true
        waitForRendering(off)
        shot(off, "dimmer-off.png")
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

    function unfold(f) {
        for (var i = 0; i < f.item.children.length; i++)
            if (f.item.children[i].unfolded !== undefined)
                f.item.children[i].unfolded = true
        waitForRendering(f)
    }

    function bounded(id, min, max, kelvin) {
        var extra = { color_temp_min: String(min), color_temp_max: String(max), color_mode: "temp" }
        if (kelvin > 0)
            extra.color_temp = String(kelvin)
        return lamp(id, "light_dimmer", extra)
    }

    function test_shotsNarrowBounds() {
        if (shotsDir === "")
            skip("no COLORTEMP_SHOTS_DIR")
        shot(frameOf(controlComponent, { modelData: bounded("n1", 3000, 5000, 4000) }), "ct-narrow-3000-5000.png")
        var two = frameOf(controlComponent, { modelData: bounded("n2", 2200, 3500, 3500) })
        compare(chipsOn(two.item).length, 1)
        shot(two, "ct-narrow-2200-3500-single-max.png")
        var near = frameOf(controlComponent, { modelData: bounded("n3", 2200, 4030, 4015) })
        compare(chipsOn(near.item).length, 1)
        shot(near, "ct-close-chips-one-lit.png")
        var light = frameOf(controlComponent, { modelData: ct("n4", "light_dimmer", 3300, "temp"),
                                                textColor: "#202020" })
        light.color = "#f2f2f2"
        shot(light, "ct-light-background.png")
    }

    function test_shotsUnknown() {
        if (shotsDir === "")
            skip("no COLORTEMP_SHOTS_DIR")
        var d = frameOf(dimmerComponent, { modelData: lamp("k1", "light_dimmer",
            { state: "80", color_temp_min: "2200", color_temp_max: "6500", color_mode: "temp" }) })
        shot(d, "dimmer-unknown-folded.png")
        unfold(d)
        shot(d, "dimmer-unknown-unfolded.png")
        var f = frameOf(controlComponent, { modelData: ct("k2", "light_dimmer", 0, "temp") })
        var slider = drag(f, 0.5, 0.7)
        verify(slider.handle.visible)
        shot(f, "ct-unknown-after-release.png")
    }

    function test_shotsRefusal() {
        if (shotsDir === "")
            skip("no COLORTEMP_SHOTS_DIR")
        var f = frameOf(controlComponent, { modelData: ct("rf", "light_dimmer", 3000, "temp") })
        harness.clearSent()
        drag(f, 0.5, 0.9)
        verify(f.item.pendingK > 4000)
        shot(f, "ct-set-ct-held.png")
        harness.pushAnswer(f.item.modelData.ioId, harness.seqs()[0], false)
        compare(f.item.pendingK, 0)
        shot(f, "ct-set-ct-refused.png")
    }

    function test_shotsRgbOffAndUnknown() {
        if (shotsDir === "")
            skip("no COLORTEMP_SHOTS_DIR")
        var off = frameOf(rgbComponent, { modelData: lamp("ro", "light_rgb",
            { state: "false", color_temp_min: "2200", color_temp_max: "6500", color_mode: "temp", color_temp: "3200" }) })
        shot(off, "rgb-item-white-mode-off.png")
        var pu = createTemporaryObject(pickerComponent, tc, { itemColor: ct("pu", "light_rgb", 0, "temp") })
        verify(pu)
        waitForRendering(pu)
        shot(pu, "rgb-picker-white-mode-unknown.png")
        pu.destroy()
        wait(50)
        var po = createTemporaryObject(pickerComponent, tc, { itemColor: lamp("po", "light_rgb",
            { state: "false", color_temp_min: "3000", color_temp_max: "5000", color_mode: "temp", color_temp: "4000" }) })
        verify(po)
        waitForRendering(po)
        shot(po, "rgb-picker-white-mode-off-narrow.png")
    }
}
