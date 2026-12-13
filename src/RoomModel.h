#ifndef ROOMMODEL_H
#define ROOMMODEL_H

#include <QObject>
#include <QStandardItemModel>
#include "qqmlhelpers.h"
#include <QQmlApplicationEngine>
#include "Common.h"
#include "IOConnection.h"

class IOBase;

class IOCache
{
public:
    static IOCache &Instance()
    {
        static IOCache cache;
        return cache;
    }

    IOBase *searchInput(QString id);
    IOBase *searchOutput(QString id);
    void addInput(IOBase *io);
    void addOutput(IOBase *io);
    void delInput(IOBase *io);
    void delOutput(IOBase *io);

    void clearCache();

private:
    IOCache() {}

    QHash<QString, IOBase *> inputCache;
    QHash<QString, IOBase *> outputCache;
};

class ScenarioSortModel: public QSortFilterProxyModel
{
    Q_OBJECT
public:
    ScenarioSortModel(QQmlApplicationEngine *eng, QObject *parent = 0):
        QSortFilterProxyModel(parent),
        engine(eng)
    {
        setDynamicSortFilter(true);
    }

    Q_INVOKABLE int indexToSource(int idx) { return mapToSource(index(idx, 0)).row(); }
    Q_INVOKABLE int indexFromSource(int idx) { return mapFromSource(index(idx, 0)).row(); }

    Q_INVOKABLE QObject *getItemModel(int idx);

protected:
    virtual bool lessThan(const QModelIndex &left, const QModelIndex &right) const;

private:
    QQmlApplicationEngine *engine;
};

class ScenarioModel: public QStandardItemModel
{
    Q_OBJECT
public:
    explicit ScenarioModel(QQmlApplicationEngine *eng, IOConnection *con, QObject *parent = 0);

    enum
    {
        RoleType = Qt::UserRole + 1,
        RoleName,
        RoleId,
    };

    Q_INVOKABLE QObject *getItemModel(int idx);

private:
    QString name, type;

    QQmlApplicationEngine *engine;
    IOConnection *connection;
};

class RoomModel: public QStandardItemModel
{
    Q_OBJECT
public:
    explicit RoomModel(QQmlApplicationEngine *eng, IOConnection *con, QObject *parent = 0);

    enum
    {
        RoleType = Qt::UserRole + 1,
        RoleHits,
        RoleName,
        RoleId,
        RoleUnit,
        RoleRW,
        RoleRoomName,
        RoleStyle,
        RoleWarning,
    };

    enum {
        LoadNormal = 0, //Load only normal IOs
        LoadAll //load everything (even camera, audio, ...)
    };

    void load(QVariantMap &roomData, ScenarioModel *scenarioModel, int load_flag);

    Q_INVOKABLE QObject *getItemModel(int idx);

signals:
    void sig_light_on(IOBase *io);
    void sig_light_off(IOBase *io);
    void has_temp_sig(bool h);
    void temp_changed_sig(double tmp);

private slots:
    void temperatureIoDestroyed();
    void temperatureIoChanged();

private:
    QString name, type, hits;

    IOBase *temperatureIo = nullptr;

    QQmlApplicationEngine *engine;
    IOConnection *connection;
};

class IOBase: public QObject, public QStandardItem
{
    Q_OBJECT

    QML_READONLY_PROPERTY_MODEL(Common::IOType, ioType, RoomModel::RoleType)
    QML_READONLY_PROPERTY_MODEL(int, ioHits, RoomModel::RoleHits)
    QML_READONLY_PROPERTY_MODEL(QString, ioName, RoomModel::RoleName)
    QML_READONLY_PROPERTY_MODEL(QString, ioId, RoomModel::RoleId)
    QML_READONLY_PROPERTY_MODEL(QString, ioStyle, RoomModel::RoleStyle)

    QML_READONLY_PROPERTY_MODEL(QString, unit, RoomModel::RoleUnit)
    QML_READONLY_PROPERTY_MODEL(bool, rw, RoomModel::RoleRW)

    QML_READONLY_PROPERTY_MODEL(QString, room_name, RoomModel::RoleRoomName)

    QML_READONLY_PROPERTY_MODEL(bool, hasWarning, RoomModel::RoleWarning)

    //`device` object of a climate (or other device-family) item, empty for a
    //plain IO. Updated by io_changed, see deviceChanged().
    Q_PROPERTY(bool hasDevice READ hasDevice NOTIFY deviceChange)
    Q_PROPERTY(QVariantMap device READ getDevice NOTIFY deviceChange)
    Q_PROPERTY(QVariantMap deviceCapabilities READ getDeviceCapabilities NOTIFY deviceChange)
    Q_PROPERTY(QVariantMap deviceState READ getDeviceState NOTIFY deviceChange)
    //When the device object was received, in ms since the epoch: what its
    //timers (a lock-out counting down) are counted from.
    Q_PROPERTY(qint64 deviceStamp READ getDeviceStamp NOTIFY deviceChange)

    Q_PROPERTY(bool stateBool READ getStateBool NOTIFY stateChange)
    Q_PROPERTY(double stateInt READ getStateInt NOTIFY stateChange)
    Q_PROPERTY(QString stateString READ getStateString NOTIFY stateChange)

    //for rgb only
    Q_PROPERTY(int stateRed READ getStateRed NOTIFY stateChange)
    Q_PROPERTY(int stateGreen READ getStateGreen NOTIFY stateChange)
    Q_PROPERTY(int stateBlue READ getStateBlue NOTIFY stateChange)

    //for shutter smart only
    Q_PROPERTY(int stateShutterPos READ getStateShutterPos NOTIFY stateChange)
    QML_READONLY_PROPERTY(bool, stateShutterBool)
    QML_READONLY_PROPERTY(QString, stateShutterTxt)
    QML_READONLY_PROPERTY(QString, stateShutterTxtAction)

    QML_READONLY_PROPERTY(QColor, rgbColor)

    //Colour temperature in kelvin; 0 when unknown or not announced. The
    //control exists only if hasColorTemp, i.e. both bounds are announced.
    Q_PROPERTY(bool hasColorTemp READ getHasColorTemp NOTIFY colorTempChange)
    Q_PROPERTY(int colorTemp READ getColorTemp NOTIFY colorTempChange)
    Q_PROPERTY(int colorTempMin READ getColorTempMin NOTIFY colorTempChange)
    Q_PROPERTY(int colorTempMax READ getColorTempMax NOTIFY colorTempChange)
    //"color" or "temp" (RGB only), empty when not announced
    Q_PROPERTY(QString colorMode READ getColorMode NOTIFY colorTempChange)

    //Status
    QML_READONLY_PROPERTY(bool, hasStatusInfo)

    QML_READONLY_PROPERTY(bool, hasStatusConnected)
    QML_READONLY_PROPERTY(bool, statusConnected)
    QML_READONLY_PROPERTY(bool, hasStatusBattLevel)
    QML_READONLY_PROPERTY(int, statusBattLevel)
    QML_READONLY_PROPERTY(bool, hasStatusWirelessSignal)
    QML_READONLY_PROPERTY(int, statusWirelessSignal)
    QML_READONLY_PROPERTY(bool, hasStatusUptime)
    QML_READONLY_PROPERTY(qint64, statusUptime)
    QML_READONLY_PROPERTY(bool, hasStatusIP)
    QML_READONLY_PROPERTY(QString, statusIP)
    QML_READONLY_PROPERTY(bool, hasStatusWifiSSID)
    QML_READONLY_PROPERTY(QString, statusWifiSSID)

public:
    IOBase(QQmlApplicationEngine *eng, IOConnection *con, int t);

    enum {
        IOInput, IOOutput
    };

    IOBase *cloneIO() const;

    void load(const QVariantMap &io);

    void checkFirstState();

    Q_INVOKABLE void sendTrue();
    Q_INVOKABLE void sendFalse();
    Q_INVOKABLE void sendInc();
    Q_INVOKABLE void sendDec();
    Q_INVOKABLE void sendDown();
    Q_INVOKABLE void sendUp();
    Q_INVOKABLE void sendStop();
    //Numbered, so that the answer comes back in commandAnswered(): returns
    //the number, unique among the commands sent through this io.
    Q_INVOKABLE int sendStringValue(QString value);
    Q_INVOKABLE void sendIntValue(double value);
    //Sent as is: rounding and clamping to the bounds is the caller's job
    Q_INVOKABLE void sendColorTemp(int kelvin);

    bool getHasColorTemp() const;
    int getColorTemp() const;
    int getColorTempMin() const;
    int getColorTempMax() const;
    QString getColorMode() const;

    bool hasDevice() const;
    QVariantMap getDevice() const;
    QVariantMap getDeviceCapabilities() const;
    QVariantMap getDeviceState() const;
    qint64 getDeviceStamp() const { return deviceStamp; }

    //The clock the stamps come from, replaceable by a test
    static void setClock(qint64 (*clock)());

    Q_INVOKABLE bool getStateBool();
    Q_INVOKABLE double getStateInt();
    Q_INVOKABLE QString getStateString();

    Q_INVOKABLE int getStateRed();
    Q_INVOKABLE int getStateGreen();
    Q_INVOKABLE int getStateBlue();

    Q_INVOKABLE int getStateShutterPos();

    Q_INVOKABLE void sendColor(QColor c);

    /* Asking the user for a new value is a UI concern: IOBase used to open the
     * dialog itself (HardwareUtils on mobile, a quickflux dispatch on desktop),
     * which is why this model could not be linked into a test without dragging
     * in half the application. The QML that owns the io now dispatches
     * ActionTypes.openAskTextForIo and each variant's main.qml decides how to
     * ask; the answer comes back through sendStringValue() above. */

private:
    QVariantMap ioData;
    qint64 deviceStamp = 0;
    int commandSeq = 0;
    QQmlApplicationEngine *engine;
    IOConnection *connection;
    int ioType;

    void sendRGB(int r, int g, int b);

private slots:
    void inputChanged(QString id, QString key, QString value);
    void outputChanged(QString id, QString key, QString value);
    void ioStatusChanged(QString id, QVariantMap statusData);
    void deviceChanged(QString id, QVariantMap newDevice);
    void commandRefusedFor(QString id);
    void commandAnsweredFor(QString id, int seq, bool ok);

signals:
    void stateChange();
    void colorTempChange();
    void deviceChange();
    //The server answered success:false to a command sent for this io
    void commandRefused();
    //The answer to a command sent by sendStringValue(), accepted or not. The
    //new state of the device is published separately, and later.
    void commandAnswered(int seq, bool ok);

    void light_on(IOBase *io);
    void light_off(IOBase *io);
};

Q_DECLARE_METATYPE(IOBase *)

#endif // ROOMMODEL_H
