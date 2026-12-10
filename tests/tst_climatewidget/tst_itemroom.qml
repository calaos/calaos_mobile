import QtQuick
import QtTest
import SharedComponents

//The room written under an item's name in lists that mix rooms (the mobile
//favorites): ItemListView.showRoom, IOName and the climate list item.
TestCase {
    id: tc
    name: "ItemRoom"
    when: windowShown
    visible: true
    width: 420
    height: 600

    Component {
        id: listComponent
        ItemListView { showHeader: false }
    }

    function find(item, name) {
        if (item.objectName === name)
            return item
        for (var i = 0; i < item.children.length; i++) {
            var r = find(item.children[i], name)
            if (r)
                return r
        }
        return null
    }

    function init() {
        harness.reset()
    }

    function climateDevice() {
        return { family: "climate", impl: "proxy",
                 capabilities: { modes: ["off", "heat"], target_temp: { min: 16, max: 30, step: 0.5, unit: "°C" } },
                 state: { mode: "heat", current_temp: 19, target_temp: 19 },
                 ios: { mode: "m", target_temp: "t" } }
    }

    function makeList(showRoom) {
        var room = harness.makeRoom([
            { id: "temp_sejour", name: "Température", gui_type: "temp", state: "18.8", visible: "true",
              room_name: "Séjour" },
            { id: "scn_lights", name: "Éteindre Toutes les Lumières", gui_type: "scenario", state: "false",
              visible: "true", rw: "true", room_name: "Général" },
            { id: "scn_noroom", name: "Sans pièce", gui_type: "scenario", state: "false",
              visible: "true", rw: "true" },
            { id: "clim_bureau", name: "Clim Bureau", gui_type: "climate", state: "heat", visible: "true",
              rw: "true", device: climateDevice(), room_name: "Bureau" }
        ])
        var list = createTemporaryObject(listComponent, tc,
                                         { model: room, showRoom: showRoom, width: 400, height: 580 })
        verify(list !== null)
        return list
    }

    //The widget the list built for row idx, once its Loader is done
    function widgetAt(list, idx) {
        tryVerify(function() {
            var d = list.itemAtIndex(idx)
            return d !== null && d.item !== null
        }, 2000)
        return list.itemAtIndex(idx).item
    }

    function test_roomUnderTheNameOfEachFavorite() {
        var list = makeList(true)

        var temp = widgetAt(list, 0)
        compare(find(temp, "ioName").text, "Température")
        compare(find(temp, "ioRoom").visible, true)
        compare(find(temp, "ioRoomText").text, "Séjour")
        compare(find(temp, "ioRoomText").color, Theme.mutedColor)

        var scn = widgetAt(list, 1)
        compare(find(scn, "ioName").text, "Éteindre Toutes les Lumières")
        compare(find(scn, "ioRoomText").text, "Général")
    }

    function test_theRoomLineMakesTheItemTaller() {
        var list = makeList(true)
        compare(widgetAt(list, 1).height, Units.dp(40) + Units.dp(16))
        // the room line sits under the name, inside the item
        var scn = widgetAt(list, 1)
        var nameItem = find(scn, "ioName")
        var roomItem = find(scn, "ioRoom")
        // the layouts place their children at polish time
        waitForRendering(scn)
        verify(roomItem.mapToItem(scn, 0, 0).y >= nameItem.mapToItem(scn, 0, 0).y + nameItem.height)
        verify(roomItem.mapToItem(scn, 0, 0).y + roomItem.height <= scn.height)
    }

    function test_anIoWithoutARoomKeepsItsSingleRow() {
        var list = makeList(true)
        var scn = widgetAt(list, 2)
        compare(find(scn, "ioRoom").visible, false)
        compare(scn.height, Units.dp(40))
    }

    function test_roomListsDoNotRepeatTheRoom() {
        // a room view (and the desktop) leaves showRoom off: one row, no room line
        var list = makeList(false)
        var temp = widgetAt(list, 0)
        compare(find(temp, "ioRoom").visible, false)
        compare(temp.height, Units.dp(40))
        compare(find(widgetAt(list, 3), "roomName").visible, false)
    }

    function test_climateShowsItsRoomBesideTheName() {
        var list = makeList(true)
        var clim = widgetAt(list, 3)
        var room = find(clim, "roomName")
        compare(room.visible, true)
        compare(room.children[1].text, "Bureau")
        // the two-row item keeps its height
        compare(clim.height, Units.dp(68))
    }
}
