import QtQuick
import QtTest
import "../../qml/SharedComponents/ColorTempLogic.js" as Logic

TestCase {
    name: "ColorTempLogic"

    function kinds(min, max) {
        return Logic.chips(min, max).map(function (c) { return c.kind + ":" + c.kelvin })
    }

    function test_hasBounds() {
        verify(Logic.hasBounds(2200, 6500))
        verify(!Logic.hasBounds(0, 6500))
        verify(!Logic.hasBounds(3000, 3000))
    }

    function test_clamp() {
        compare(Logic.clampKelvin(1000, 2200, 6500), 2200)
        compare(Logic.clampKelvin(9000, 2200, 6500), 6500)
        compare(Logic.clampKelvin(3200.4, 2200, 6500), 3200)
    }

    function test_chipsFullRange() {
        compare(kinds(2200, 6500).join(","), "warm:2700,neutral:4000,cold:6500")
    }

    function test_chipsNarrowRange() {
        compare(kinds(3000, 5000).join(","), "min:3000,neutral:4000,max:5000")
    }

    function test_chipsSingleOutOnSameSide() {
        compare(kinds(2200, 3500).join(","), "warm:2700,max:3500")
    }

    function test_chipActive() {
        var c = Logic.chips(2200, 6500)
        verify(Logic.chipActive(c[0], 2700))
        verify(!Logic.chipActive(c[0], 2701))
    }

    function test_whiteTarget() {
        compare(Logic.whiteTarget(3300, 2200, 6500), 3300)
        compare(Logic.whiteTarget(0, 2000, 6000), 4000)
    }

    function test_valueText() {
        compare(Logic.valueText(0), "—")
        compare(Logic.valueText(3200), "3200 K")
    }

    function test_swatchAnchors() {
        compare(Logic.swatchColor(2200), "#ffb25e")
        compare(Logic.swatchColor(4000), "#fff0dc")
        compare(Logic.swatchColor(6500), "#c3d8ff")
    }
}
