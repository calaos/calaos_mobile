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

    //A bound at the kelvin of an in-range preset gives only the preset chip
    function test_chipsBoundEqualToPresetIsDropped() {
        compare(kinds(2000, 2700).join(","), "warm:2700")
        compare(kinds(4000, 6500).join(","), "neutral:4000,cold:6500")
        compare(kinds(2700, 6500).join(","), "warm:2700,neutral:4000,cold:6500")
        compare(kinds(2200, 4000).join(","), "warm:2700,neutral:4000")
    }

    function test_chipsBoundEqualToPresetLightsOneChip() {
        var lo = Logic.chips(2000, 2700)
        compare(lo.filter(function (c) { return Logic.chipActive(c, 2700) }).length, 1)
        var hi = Logic.chips(4000, 6500)
        compare(hi.filter(function (c) { return Logic.chipActive(c, 4000) }).length, 1)
    }

    //Two chips less than 1 % apart: only the closest one lights
    function test_activeChipIsSingleOnCloseBounds() {
        var c = Logic.chips(2700, 2720)
        compare(c.length, 2)
        compare(Logic.activeChip(c, 2706), 0)
        compare(Logic.activeChip(c, 2714), 1)
        compare(Logic.activeChip(c, 2000), -1)
        compare(Logic.activeChip(c, 0), -1)
    }

    function test_activeChipOnFullRange() {
        var c = Logic.chips(2200, 6500)
        compare(Logic.activeChip(c, 2703), 0)
        compare(Logic.activeChip(c, 6494), 2)
        compare(Logic.activeChip(c, 3300), -1)
    }

    function test_chipActive() {
        var c = Logic.chips(2200, 6500)
        verify(Logic.chipActive(c[0], 2700))
        verify(!Logic.chipActive(c[0], 2650))
        verify(!Logic.chipActive(c[0], 0))
    }

    //Mired round trip: 2700 K is echoed as 2703 K and 6500 K as 6494 K
    function test_chipActiveToleratesTheMiredEcho() {
        var c = Logic.chips(2200, 6500)
        verify(Logic.chipActive(c[0], 2703))
        verify(Logic.chipActive(c[2], 6494))
        verify(!Logic.chipActive(c[1], 2703))
        verify(!Logic.chipActive(c[2], 6400))
    }

    function test_chipActiveOnBoundChips() {
        var c = Logic.chips(3000, 5000)
        verify(Logic.chipActive(c[0], 3030))
        verify(!Logic.chipActive(c[0], 3031))
        verify(Logic.chipActive(c[2], 4960))
        verify(!Logic.chipActive(c[2], 4949))
        //4500-6500: Min then Cold, no Warm and no Neutral
        c = Logic.chips(4500, 6500)
        compare(c.map(function (x) { return x.kind }).join(","), "min,cold")
        verify(Logic.chipActive(c[0], 4540))
        verify(!Logic.chipActive(c[1], 4540))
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
