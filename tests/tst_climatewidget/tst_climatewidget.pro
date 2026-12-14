TEMPLATE = app
TARGET = tst_climatewidget

include(../common.pri)

# Qt Quick Test: ClimateLogic.js and IOClimate against a real IOBase, so that
# a rename of an IOBase property breaks this test and not just the app.
QT += quick qmltest
CONFIG += qmltestcase

DEFINES += QUICK_TEST_SOURCE_DIR=\\\"$$PWD\\\"
DEFINES += CALAOS_STUB_QML_DIR=\\\"$$PWD/stubs\\\"
DEFINES += CALAOS_FONTS_DIR=\\\"$$clean_path($$PWD/../../fonts)\\\"
DEFINES += CALAOS_LANG_DIR=\\\"$$clean_path($$PWD/../../lang)\\\"
DEFINES += CALAOS_QML_DIR=\\\"$$clean_path($$PWD/../../qml)\\\"

RESOURCES += $$PWD/../../img_desktop.qrc

HEADERS += \
    $$SRC_DIR/Common.h \
    $$SRC_DIR/IOConnection.h \
    $$SRC_DIR/IOTypeRegistry.h \
    $$SRC_DIR/JsonKeys.h \
    $$SRC_DIR/RoomModel.h

SOURCES += \
    $$SRC_DIR/Common.cpp \
    $$SRC_DIR/IOTypeRegistry.cpp \
    $$SRC_DIR/RoomModel.cpp \
    tst_climatewidget.cpp

OTHER_FILES += \
    tst_itemroom.qml \
    tst_colortemplogic.qml \
    tst_colortempcontrol.qml \
    tst_colortempfold.qml \
    tst_climatelogic.qml \
    tst_timerangelogic.qml \
    tst_timerangeeditor.qml \
    tst_timerangecaptures.qml \
    tst_climatemodel.qml \
    tst_climateprogramcard.qml \
    tst_climatesheet.qml \
    tst_climatetranslation.qml \
    tst_climatedialog.qml \
    tst_climatedrafts.qml \
    tst_climatelistitem.qml \
    tst_iconitem.qml \
    tst_overlayclosemobile.qml \
    tst_overlayclosedesktop.qml \
    tst_climateshots.qml \
    tst_climatecapturesmobile.qml \
    tst_climatecapturesdesktop.qml \
    tst_climateprogramshotsmobile.qml \
    tst_climateprogramshotsdesktop.qml \
    tst_climateprogramstripsshots.qml \
    stubs/QuickFlux/qmldir
