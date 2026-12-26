#include <gtest/gtest.h>

#include "../../../windowplacement.h"

#include <QDir>
#include <QFile>
#include <QSettings>
#include <QTemporaryDir>

namespace {

WindowPlacement::ScreenDescriptor makeScreen(const QString &name,
                                             const QString &mfg,
                                             const QString &model,
                                             const QString &serial,
                                             const QRect &geom)
{
    WindowPlacement::ScreenDescriptor s;
    s.name = name;
    s.manufacturer = mfg;
    s.model = model;
    s.serialNumber = serial;
    s.geometry = geom;
    s.availableGeometry = geom;
    return s;
}

} // namespace

TEST(WindowPlacement, MatchScreenIndexPrefersNameAndSerialThenSerialThenNameThenUniqueModel)
{
    const QList<WindowPlacement::ScreenDescriptor> screens = {
        makeScreen(QStringLiteral("DP-1"), QStringLiteral("Dell"), QStringLiteral("U2720Q"), QStringLiteral("SN-A"), QRect(0, 0, 1920, 1080)),
        makeScreen(QStringLiteral("HDMI-A-1"), QStringLiteral("LG"), QStringLiteral("27UP850"), QStringLiteral("SN-B"), QRect(1920, 0, 1920, 1080)),
        makeScreen(QStringLiteral("DP-2"), QStringLiteral("BenQ"), QStringLiteral("PD2700U"), QString(), QRect(-1920, 0, 1920, 1080)),
    };

    // Exact name + serial match
    {
        WindowPlacement::SavedWindowPlacement saved;
        saved.screenName = QStringLiteral("HDMI-A-1");
        saved.screenSerial = QStringLiteral("SN-B");
        EXPECT_EQ(WindowPlacement::matchScreenIndex(screens, saved, 0), 1);
    }

    // Serial-only match after moving cable between connectors
    {
        WindowPlacement::SavedWindowPlacement saved;
        saved.screenName = QStringLiteral("DP-9");
        saved.screenSerial = QStringLiteral("SN-B");
        EXPECT_EQ(WindowPlacement::matchScreenIndex(screens, saved, 0), 1);
    }

    // Exact name match when serial is empty
    {
        WindowPlacement::SavedWindowPlacement saved;
        saved.screenName = QStringLiteral("DP-2");
        EXPECT_EQ(WindowPlacement::matchScreenIndex(screens, saved, 0), 2);
    }

    // Unique manufacturer + model match
    {
        WindowPlacement::SavedWindowPlacement saved;
        saved.screenName = QStringLiteral("OLD-PORT");
        saved.screenManufacturer = QStringLiteral("BenQ");
        saved.screenModel = QStringLiteral("PD2700U");
        EXPECT_EQ(WindowPlacement::matchScreenIndex(screens, saved, 0), 2);
    }

    // Fallback to valid index
    {
        WindowPlacement::SavedWindowPlacement saved;
        saved.screenName = QStringLiteral("REMOVED");
        saved.screenIndex = 1;
        EXPECT_EQ(WindowPlacement::matchScreenIndex(screens, saved, 0), 1);
    }

    // Disconnected monitor with out-of-range index falls back to primary
    {
        WindowPlacement::SavedWindowPlacement saved;
        saved.screenName = QStringLiteral("REMOVED");
        saved.screenIndex = 5;
        EXPECT_EQ(WindowPlacement::matchScreenIndex(screens, saved, 0), 0);
    }
}

TEST(WindowPlacement, ComputeClampedRectHandlesDefaultNegativeCoordsAndOversize)
{
    const QRect primaryAvail(0, 0, 1920, 1040);
    const QRect leftMonitorAvail(-1920, 0, 1920, 1080);

    // Default centered on primary
    {
        WindowPlacement::SavedWindowPlacement saved;
        const QRect r = WindowPlacement::computeClampedRect(primaryAvail, saved, true);
        EXPECT_EQ(r.width(), 1328);
        EXPECT_EQ(r.height(), 720);
        EXPECT_EQ(r.x(), (1920 - 1328) / 2);
        EXPECT_EQ(r.y(), (1040 - 720) / 2);
    }

    // Restores relative position on left monitor (negative global X)
    {
        WindowPlacement::SavedWindowPlacement saved;
        saved.hasSavedPlacement = true;
        saved.hasRelPos = true;
        saved.relX = 100;
        saved.relY = 50;
        saved.width = 1024;
        saved.height = 600;
        const QRect r = WindowPlacement::computeClampedRect(leftMonitorAvail, saved, false);
        EXPECT_EQ(r, QRect(-1820, 50, 1024, 600));
    }

    // Clamps oversized & off-screen coordinates into availableGeometry
    {
        WindowPlacement::SavedWindowPlacement saved;
        saved.hasSavedPlacement = true;
        saved.hasRelPos = true;
        saved.relX = 5000;
        saved.relY = 4000;
        saved.width = 3000;
        saved.height = 2000;
        const QRect r = WindowPlacement::computeClampedRect(primaryAvail, saved, false);
        EXPECT_EQ(r, QRect(0, 0, 1920, 1040));
    }
}

TEST(WindowPlacement, ReadAndClearConfigRemovesAllWindowsAndOpenAuxIds)
{
    QTemporaryDir dir;
    ASSERT_TRUE(dir.isValid());
    const QString cfgPath = QDir(dir.path()).filePath(QStringLiteral("KVision.conf"));

    {
        QSettings s(cfgPath, QSettings::IniFormat);
        s.setValue(QStringLiteral("openAuxiliaryIds"), QStringLiteral("1,2"));
        s.beginGroup(QStringLiteral("RootWindow"));
        s.setValue(QStringLiteral("hasSavedPlacement"), true);
        s.setValue(QStringLiteral("screenName"), QStringLiteral("DP-1"));
        s.setValue(QStringLiteral("screenSerial"), QStringLiteral("SN-1"));
        s.setValue(QStringLiteral("relX"), 40);
        s.setValue(QStringLiteral("relY"), 60);
        s.setValue(QStringLiteral("width"), 1200);
        s.setValue(QStringLiteral("height"), 700);
        s.setValue(QStringLiteral("windowState"), QStringLiteral("fullscreen"));
        s.setValue(QStringLiteral("fullScreen"), true);
        s.endGroup();
        s.beginGroup(QStringLiteral("AuxiliaryWindow_2"));
        s.setValue(QStringLiteral("hasSavedPlacement"), true);
        s.setValue(QStringLiteral("screenName"), QStringLiteral("HDMI-A-1"));
        s.setValue(QStringLiteral("windowState"), QStringLiteral("maximized"));
        s.endGroup();
        s.sync();
    }

    const auto rootSaved = WindowPlacement::readPlacementFromConfig(cfgPath, QStringLiteral("RootWindow"));
    EXPECT_TRUE(rootSaved.hasSavedPlacement);
    EXPECT_EQ(rootSaved.screenName, QStringLiteral("DP-1"));
    EXPECT_EQ(rootSaved.screenSerial, QStringLiteral("SN-1"));
    EXPECT_TRUE(rootSaved.hasRelPos);
    EXPECT_EQ(rootSaved.relX, 40);
    EXPECT_EQ(rootSaved.relY, 60);
    EXPECT_EQ(rootSaved.windowState, QStringLiteral("fullscreen"));

    const auto auxSaved = WindowPlacement::readPlacementFromConfig(cfgPath, QStringLiteral("AuxiliaryWindow_2"));
    EXPECT_TRUE(auxSaved.hasSavedPlacement);
    EXPECT_EQ(auxSaved.windowState, QStringLiteral("maximized"));

    WindowPlacement::clearAllPlacementsInConfig(cfgPath);

    const auto rootCleared = WindowPlacement::readPlacementFromConfig(cfgPath, QStringLiteral("RootWindow"));
    EXPECT_FALSE(rootCleared.hasSavedPlacement);
    EXPECT_TRUE(rootCleared.screenName.isEmpty());
    EXPECT_EQ(rootCleared.windowState, QStringLiteral("windowed"));

    const auto auxCleared = WindowPlacement::readPlacementFromConfig(cfgPath, QStringLiteral("AuxiliaryWindow_2"));
    EXPECT_FALSE(auxCleared.hasSavedPlacement);

    QSettings check(cfgPath, QSettings::IniFormat);
    check.sync();
    EXPECT_FALSE(check.contains(QStringLiteral("openAuxiliaryIds")));
}

TEST(WindowPlacement, ParseKWinPrimaryConnectorMatchesActiveSetupByPriorityAndPosition)
{
    const QByteArray json = R"([
        {
            "name": "outputs",
            "data": [
                { "connectorName": "HDMI-A-1", "uuid": "uuid-hdmi1" },
                { "connectorName": "DP-3", "uuid": "uuid-dp3" },
                { "connectorName": "HDMI-A-2", "uuid": "uuid-hdmi2" }
            ]
        },
        {
            "name": "setups",
            "data": [
                {
                    "lidClosed": false,
                    "outputs": [
                        { "enabled": true, "outputIndex": 0, "position": { "x": 0, "y": 360 }, "priority": 2 },
                        { "enabled": true, "outputIndex": 1, "position": { "x": 1920, "y": 0 }, "priority": 1 },
                        { "enabled": false, "outputIndex": 2, "position": { "x": 4480, "y": 0 }, "priority": 3 }
                    ]
                },
                {
                    "lidClosed": false,
                    "outputs": [
                        { "enabled": true, "outputIndex": 0, "position": { "x": 0, "y": 360 }, "priority": 2 },
                        { "enabled": true, "outputIndex": 1, "position": { "x": 1920, "y": 0 }, "priority": 1 },
                        { "enabled": true, "outputIndex": 2, "position": { "x": 4480, "y": 0 }, "priority": 3 }
                    ]
                }
            ]
        }
    ])";

    const QList<WindowPlacement::ScreenDescriptor> twoMonitors = {
        makeScreen(QStringLiteral("HDMI-A-1"), QString(), QString(), QString(), QRect(0, 360, 1920, 1080)),
        makeScreen(QStringLiteral("DP-3"), QString(), QString(), QString(), QRect(1920, 0, 2560, 1440)),
    };
    EXPECT_EQ(WindowPlacement::parseKWinPrimaryConnector(json, twoMonitors), QStringLiteral("DP-3"));

    const QList<WindowPlacement::ScreenDescriptor> threeMonitors = {
        makeScreen(QStringLiteral("HDMI-A-1"), QString(), QString(), QString(), QRect(0, 360, 1920, 1080)),
        makeScreen(QStringLiteral("DP-3"), QString(), QString(), QString(), QRect(1920, 0, 2560, 1440)),
        makeScreen(QStringLiteral("HDMI-A-2"), QString(), QString(), QString(), QRect(4480, 0, 2648, 1490)),
    };
    EXPECT_EQ(WindowPlacement::parseKWinPrimaryConnector(json, threeMonitors), QStringLiteral("DP-3"));

    // Legacy/older KWin 6 outputId UUID format
    const QByteArray uuidJson = R"([
        {
            "name": "outputs",
            "data": [
                { "connectorName": "HDMI-A-1", "uuid": "uuid-a" },
                { "connectorName": "DP-3", "uuid": "uuid-b" }
            ]
        },
        {
            "name": "setups",
            "data": [
                {
                    "lidClosed": false,
                    "outputs": [
                        { "enabled": true, "outputId": "uuid-a", "position": { "x": 0, "y": 0 }, "priority": 2 },
                        { "enabled": true, "outputId": "uuid-b", "position": { "x": 1920, "y": 0 }, "priority": 1 }
                    ]
                }
            ]
        }
    ])";
    EXPECT_EQ(WindowPlacement::parseKWinPrimaryConnector(uuidJson, twoMonitors), QStringLiteral("DP-3"));

    // No matching active topology returns empty
    const QList<WindowPlacement::ScreenDescriptor> singleMonitor = {
        makeScreen(QStringLiteral("DP-9"), QString(), QString(), QString(), QRect(0, 0, 1920, 1080)),
    };
    EXPECT_TRUE(WindowPlacement::parseKWinPrimaryConnector(json, singleMonitor).isEmpty());
}

TEST(WindowPlacement, ParseGnomePrimaryConnectorSelectsPrimaryInMatchingConfiguration)
{
    const QByteArray xml = R"(
<monitors version="2">
  <configuration>
    <logicalmonitor>
      <x>0</x>
      <y>0</y>
      <primary>yes</primary>
      <monitor>
        <monitorspec><connector>eDP-1</connector></monitorspec>
      </monitor>
    </logicalmonitor>
  </configuration>
  <configuration>
    <logicalmonitor>
      <x>0</x>
      <y>0</y>
      <monitor>
        <monitorspec><connector>HDMI-A-1</connector></monitorspec>
      </monitor>
    </logicalmonitor>
    <logicalmonitor>
      <x>1920</x>
      <y>0</y>
      <primary>yes</primary>
      <monitor>
        <monitorspec><connector>DP-3</connector></monitorspec>
      </monitor>
    </logicalmonitor>
  </configuration>
</monitors>
)";

    const QList<WindowPlacement::ScreenDescriptor> screens = {
        makeScreen(QStringLiteral("HDMI-A-1"), QString(), QString(), QString(), QRect(0, 0, 1920, 1080)),
        makeScreen(QStringLiteral("DP-3"), QString(), QString(), QString(), QRect(1920, 0, 2560, 1440)),
    };
    EXPECT_EQ(WindowPlacement::parseGnomePrimaryConnector(xml, screens), QStringLiteral("DP-3"));

    const QList<WindowPlacement::ScreenDescriptor> otherScreens = {
        makeScreen(QStringLiteral("DP-1"), QString(), QString(), QString(), QRect(0, 0, 1920, 1080)),
        makeScreen(QStringLiteral("DP-2"), QString(), QString(), QString(), QRect(1920, 0, 1920, 1080)),
    };
    EXPECT_TRUE(WindowPlacement::parseGnomePrimaryConnector(xml, otherScreens).isEmpty());
}

TEST(WindowPlacement, ResolvePrimaryScreenIndexRespectsWaylandFlagAndFallbacks)
{
    QTemporaryDir dir;
    ASSERT_TRUE(dir.isValid());

    const QList<WindowPlacement::ScreenDescriptor> screens = {
        makeScreen(QStringLiteral("HDMI-A-1"), QString(), QString(), QString(), QRect(0, 360, 1920, 1080)),
        makeScreen(QStringLiteral("DP-3"), QString(), QString(), QString(), QRect(1920, 0, 2560, 1440)),
    };

    // Empty config dir falls back to Qt primary index
    EXPECT_EQ(WindowPlacement::resolvePrimaryScreenIndex(screens, 0, true, dir.path()), 0);
    EXPECT_EQ(WindowPlacement::resolvePrimaryScreenIndex(screens, 1, false, dir.path()), 1);

    // GNOME monitors.xml used when kwinoutputconfig.json is absent
    {
        QFile f(QDir(dir.path()).filePath(QStringLiteral("monitors.xml")));
        ASSERT_TRUE(f.open(QIODevice::WriteOnly));
        f.write(R"(
<monitors version="2">
  <configuration>
    <logicalmonitor>
      <x>0</x><y>360</y>
      <monitor><monitorspec><connector>HDMI-A-1</connector></monitorspec></monitor>
    </logicalmonitor>
    <logicalmonitor>
      <x>1920</x><y>0</y><primary>yes</primary>
      <monitor><monitorspec><connector>DP-3</connector></monitorspec></monitor>
    </logicalmonitor>
  </configuration>
</monitors>)");
        f.close();
    }
    EXPECT_EQ(WindowPlacement::resolvePrimaryScreenIndex(screens, 0, false, dir.path()), 0);
    EXPECT_EQ(WindowPlacement::resolvePrimaryScreenIndex(screens, 0, true, dir.path()), 1);

    // KWin config overrides when present
    {
        QFile f(QDir(dir.path()).filePath(QStringLiteral("kwinoutputconfig.json")));
        ASSERT_TRUE(f.open(QIODevice::WriteOnly));
        f.write(R"([
            { "name": "outputs", "data": [ { "connectorName": "HDMI-A-1" }, { "connectorName": "DP-3" } ] },
            { "name": "setups", "data": [ { "lidClosed": false, "outputs": [
                { "enabled": true, "outputIndex": 0, "position": { "x": 0, "y": 360 }, "priority": 1 },
                { "enabled": true, "outputIndex": 1, "position": { "x": 1920, "y": 0 }, "priority": 2 }
            ] } ] }
        ])");
        f.close();
    }
    EXPECT_EQ(WindowPlacement::resolvePrimaryScreenIndex(screens, 1, true, dir.path()), 0);
    EXPECT_EQ(WindowPlacement::resolvePrimaryScreenIndex(screens, 1, false, dir.path()), 1);
}
