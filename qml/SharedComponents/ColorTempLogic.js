.pragma library

//Pure helpers behind the colour-temperature controls. Nothing here is
//optimistic: the UI shows what the server announced and these functions only
//decide what to offer and what to send.

var WARM = 2700
var NEUTRAL = 4000
var COLD = 6500

//Anchors of the approximate colour of white at a given temperature
var STOPS = [
    { k: 2200, c: [0xff, 0xb2, 0x5e] },
    { k: 2700, c: [0xff, 0xc8, 0x90] },
    { k: 4000, c: [0xff, 0xf0, 0xdc] },
    { k: 5500, c: [0xf4, 0xf6, 0xff] },
    { k: 6500, c: [0xc3, 0xd8, 0xff] }
]

//The control exists only when the server announced both bounds
function hasBounds(min, max) {
    return min > 0 && max > min
}

//Rounded and clamped to the announced bounds: what set_ct may carry
function clampKelvin(k, min, max) {
    var v = Math.round(k)
    if (v < min) return min
    if (v > max) return max
    return v
}

//Presets offered for [min, max]. A preset outside the bounds is replaced by
//the bound it fell off (kind "min" or "max"); two presets falling off the same
//side give a single chip. A bound at the kelvin of an in-range preset gives
//only the preset chip. Each chip: { kind, kelvin }.
function chips(min, max) {
    var presets = [
        { kind: "warm", kelvin: WARM },
        { kind: "neutral", kelvin: NEUTRAL },
        { kind: "cold", kelvin: COLD }
    ]
    var out = []
    var haveMin = false
    var haveMax = false
    for (var i = 0; i < presets.length; ++i) {
        var p = presets[i]
        if (p.kelvin < min) {
            if (!haveMin) out.push({ kind: "min", kelvin: min })
            haveMin = true
        } else if (p.kelvin > max) {
            if (!haveMax) out.push({ kind: "max", kelvin: max })
            haveMax = true
        } else {
            out.push(p)
        }
    }
    return out.filter(function (c) {
        if (c.kind !== "min" && c.kind !== "max")
            return true
        return !out.some(function (o) {
            return o.kind !== "min" && o.kind !== "max" && o.kelvin === c.kelvin
        })
    })
}

//A chip is on within 1 % of its temperature: a mired light echoes 2700 K as
//2703 K and 6500 K as 6494 K. chip.kelvin is already inside the bounds.
function chipActive(chip, value) {
    return near(value, chip.kelvin)
}

//Index of the single chip to light: the closest one within its 1 %, else -1.
//Chips whose bounds are less than 1 % apart would otherwise both light.
function activeChip(chips, value) {
    var best = -1
    var bestDist = Infinity
    for (var i = 0; i < chips.length; ++i) {
        if (!chipActive(chips[i], value))
            continue
        var d = Math.abs(value - chips[i].kelvin)
        if (d < bestDist) {
            best = i
            bestDist = d
        }
    }
    return best
}

//Same 1 % tolerance, to match a server echo against the value just sent
function near(value, target) {
    return value > 0 && Math.abs(value - target) <= target * 0.01
}

//Temperature sent when switching an RGB light to white: the last known one,
//else the middle of the bounds
function whiteTarget(lastKnown, min, max) {
    if (lastKnown > 0) return clampKelvin(lastKnown, min, max)
    return clampKelvin((min + max) / 2, min, max)
}

function valueText(k) {
    return k > 0 ? k + " K" : "—"
}

function hex2(n) {
    var s = Math.round(n).toString(16)
    return s.length < 2 ? "0" + s : s
}

//Colour of white at temperature k, interpolated piecewise between STOPS
function swatchColor(k) {
    var last = STOPS.length - 1
    var c
    if (k <= STOPS[0].k) {
        c = STOPS[0].c
    } else if (k >= STOPS[last].k) {
        c = STOPS[last].c
    } else {
        var i = 0
        while (k > STOPS[i + 1].k) ++i
        var a = STOPS[i], b = STOPS[i + 1]
        var t = (k - a.k) / (b.k - a.k)
        c = [a.c[0] + (b.c[0] - a.c[0]) * t,
             a.c[1] + (b.c[1] - a.c[1]) * t,
             a.c[2] + (b.c[2] - a.c[2]) * t]
    }
    return "#" + hex2(c[0]) + hex2(c[1]) + hex2(c[2])
}
