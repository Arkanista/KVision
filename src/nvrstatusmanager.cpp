#include "nvrstatusmanager.h"
#include "hikvisionmanager.h"
#include "context.h"
#include <QSettings>
#include <QDebug>
#include <QCoreApplication>
#include <QDateTime>

NvrStatusManager* NvrStatusManager::m_instance = nullptr;

NvrStatusManager::NvrStatusManager(QObject *parent)
    : QObject(parent)
{
    m_instance = this;
    loadSettings();

    // Start 5-minute periodic check timer
    m_timer = new QTimer(this);
    m_timer->setInterval(300000); // 5 minutes (300,000 ms)
    connect(m_timer, &QTimer::timeout, this, &NvrStatusManager::startCheck);

    if (m_monitoringEnabled && hasConfiguredRecorders()) {
        m_timer->start();
    }

    // Run first check after a short delay (e.g., 5 seconds) to allow initial sessions to settle
    QTimer::singleShot(Context::isDemoMode() ? 300 : 5000, this, [this]() {
        if (m_monitoringEnabled && hasConfiguredRecorders()) {
            startCheck();
        }
    });
}

NvrStatusManager::~NvrStatusManager()
{
    if (m_timer) {
        m_timer->stop();
    }
    m_instance = nullptr;
}

NvrStatusManager* NvrStatusManager::instance()
{
    return m_instance;
}

bool NvrStatusManager::hasConfiguredRecorders() const
{
    if (QCoreApplication::arguments().contains("--simulate-error")) {
        return true;
    }
    QString jsonStr = m_cachedRecordersJson;
    if (jsonStr.isEmpty()) {
        QString path = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QSettings settings(path, QSettings::IniFormat);
        settings.sync();
        jsonStr = settings.value("Hikvision/recordersJson", "[]").toString();
    }
    QJsonDocument doc = QJsonDocument::fromJson(jsonStr.toUtf8());
    return !doc.array().isEmpty();
}

void NvrStatusManager::setMonitoringEnabled(bool val)
{
    if (m_monitoringEnabled != val) {
        m_monitoringEnabled = val;
        emit monitoringEnabledChanged();
        saveSettings();
        onRecordersChanged();
    }
}

void NvrStatusManager::setCheckOffline(bool val)
{
    if (m_checkOffline != val) {
        m_checkOffline = val;
        emit checkOfflineChanged();
        saveSettings();
        startCheck();
    }
}

void NvrStatusManager::setCheckCpu(bool val)
{
    if (m_checkCpu != val) {
        m_checkCpu = val;
        emit checkCpuChanged();
        saveSettings();
        startCheck();
    }
}

void NvrStatusManager::setCheckHw(bool val)
{
    if (m_checkHw != val) {
        m_checkHw = val;
        emit checkHwChanged();
        saveSettings();
        startCheck();
    }
}

void NvrStatusManager::setCheckHdd(bool val)
{
    if (m_checkHdd != val) {
        m_checkHdd = val;
        emit checkHddChanged();
        saveSettings();
        startCheck();
    }
}

void NvrStatusManager::setCheckUnformatted(bool val)
{
    if (m_checkUnformatted != val) {
        m_checkUnformatted = val;
        emit checkUnformattedChanged();
        saveSettings();
        startCheck();
    }
}

void NvrStatusManager::setCheckFull(bool val)
{
    if (m_checkFull != val) {
        m_checkFull = val;
        emit checkFullChanged();
        saveSettings();
        startCheck();
    }
}

void NvrStatusManager::checkNow()
{
    startCheck();
}

void NvrStatusManager::reorderCheckedRecorders()
{
    QString jsonStr = m_cachedRecordersJson;
    if (jsonStr.isEmpty()) {
        QString path = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QSettings settings(path, QSettings::IniFormat);
        settings.sync();
        jsonStr = settings.value("Hikvision/recordersJson", "[]").toString();
    }
    QJsonDocument doc = QJsonDocument::fromJson(jsonStr.toUtf8());
    QJsonArray recorders = doc.array();

    if (recorders.isEmpty() || m_rawCheckedRecorders.isEmpty()) {
        return;
    }

    QVariantList reordered;
    QSet<int> matchedIndices;

    for (const QJsonValue &val : recorders) {
        QJsonObject rObj = val.toObject();
        QString ip = rObj.value("ip").toString();
        QString name = rObj.value("name").toString();
        if (name.isEmpty()) name = ip;

        // Match first on both IP and Name
        for (int i = 0; i < m_rawCheckedRecorders.size(); ++i) {
            if (matchedIndices.contains(i)) continue;
            QVariantMap curMap = m_rawCheckedRecorders[i].toMap();
            QString curIp = curMap.value("ip").toString();
            QString curName = curMap.value("name").toString();

            if (curIp == ip && curName == name) {
                reordered.append(m_rawCheckedRecorders[i]);
                matchedIndices.insert(i);
                break;
            }
        }

        // Fallback match on IP only if name differed
        for (int i = 0; i < m_rawCheckedRecorders.size(); ++i) {
            if (matchedIndices.contains(i)) continue;
            QVariantMap curMap = m_rawCheckedRecorders[i].toMap();
            QString curIp = curMap.value("ip").toString();

            if (curIp == ip) {
                reordered.append(m_rawCheckedRecorders[i]);
                matchedIndices.insert(i);
                break;
            }
        }
    }

    for (int i = 0; i < m_rawCheckedRecorders.size(); ++i) {
        if (!matchedIndices.contains(i)) {
            reordered.append(m_rawCheckedRecorders[i]);
        }
    }

    m_rawCheckedRecorders = reordered;
    applyMuting();
    emit checkedRecordersChanged();
}

void NvrStatusManager::onRecordersChanged(const QString &jsonStr)
{
    if (!jsonStr.isEmpty()) {
        m_cachedRecordersJson = jsonStr;
    }
    emit hasConfiguredRecordersChanged();

    if (!hasConfiguredRecorders() || !m_monitoringEnabled) {
        if (m_timer->isActive()) {
            m_timer->stop();
        }
        m_rawErrors.clear();
        m_rawCheckedRecorders.clear();
        m_errors.clear();
        emit errorsChanged();
        m_checkedRecorders.clear();
        emit checkedRecordersChanged();
        if (m_hasErrors) {
            m_hasErrors = false;
            emit hasErrorsChanged();
        }
    } else {
        reorderCheckedRecorders();

        if (!m_timer->isActive()) {
            m_timer->start();
        }
        startCheck();
    }
}

void NvrStatusManager::startCheck()
{
    if (m_isChecking) {
        m_pendingCheck = true;
        return;
    }
    if (!m_monitoringEnabled || !hasConfiguredRecorders()) {
        if (m_timer->isActive()) {
            m_timer->stop();
        }
        m_rawErrors.clear();
        m_rawCheckedRecorders.clear();
        m_errors.clear();
        emit errorsChanged();
        m_checkedRecorders.clear();
        emit checkedRecordersChanged();
        if (m_hasErrors) {
            m_hasErrors = false;
            emit hasErrorsChanged();
        }
        return;
    }

    m_isChecking = true;
    emit isCheckingChanged();

    // Read latest recorders Json from in-memory cache or local config
    QString jsonStr = m_cachedRecordersJson;
    if (jsonStr.isEmpty()) {
        QString path = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QSettings settings(path, QSettings::IniFormat);
        settings.sync();
        jsonStr = settings.value("Hikvision/recordersJson", "[]").toString();
    }
    QJsonDocument doc = QJsonDocument::fromJson(jsonStr.toUtf8());
    QJsonArray recorders = doc.array();

    if (Context::isDemoMode()) {
        const QString lastCheckTime = QDateTime::currentDateTime().toString("dd.MM.yyyy hh:mm:ss");
        QVariantList demoChecked;
        for (int i = 0; i < recorders.size(); ++i) {
            const QJsonObject recorder = recorders[i].toObject();
            const QString ip = recorder.value("ip").toString();
            QString name = recorder.value("name").toString();
            if (name.isEmpty()) name = ip;

            QVariantMap rec;
            rec["name"] = name;
            rec["ip"] = ip;
            rec["lastCheck"] = lastCheckTime;
            rec["hasError"] = false;
            rec["errors"] = QVariantList();
            demoChecked.append(rec);
        }
        onCheckFinished(QVariantList(), demoChecked);
        return;
    }

    QVariantMap configs;
    configs["checkOffline"] = m_checkOffline;
    configs["checkCpu"] = m_checkCpu;
    configs["checkHw"] = m_checkHw;
    configs["checkHdd"] = m_checkHdd;
    configs["checkUnformatted"] = m_checkUnformatted;
    configs["checkFull"] = m_checkFull;

    QThread *thread = new QThread();
    NvrStatusWorker *worker = new NvrStatusWorker(recorders, configs);
    worker->moveToThread(thread);

    connect(thread, &QThread::started, worker, &NvrStatusWorker::run);
    connect(worker, &NvrStatusWorker::finished, this, &NvrStatusManager::onCheckFinished);
    connect(worker, &NvrStatusWorker::finished, thread, &QThread::quit);
    connect(worker, &NvrStatusWorker::finished, worker, &QObject::deleteLater);
    connect(thread, &QThread::finished, thread, &QObject::deleteLater);

    thread->start();
}

void NvrStatusManager::onCheckFinished(const QVariantList &errors, const QVariantList &checkedRecorders)
{
    m_isChecking = false;
    emit isCheckingChanged();

    m_rawErrors = errors;
    m_rawCheckedRecorders = checkedRecorders;

    reorderCheckedRecorders();
    applyMuting();

    qDebug() << "[NvrStatusManager] Checked NVRs. Error count (raw/filtered):" << m_rawErrors.size() << "/" << m_errors.size()
             << "Checked count:" << m_checkedRecorders.size();

    if (m_pendingCheck) {
        m_pendingCheck = false;
        startCheck();
    }
}

void NvrStatusManager::applyMuting()
{
    QVariantList filteredCheckedRecorders;
    QVariantList filteredErrors;

    for (const QVariant &v : m_rawCheckedRecorders) {
        QVariantMap rec = v.toMap();
        QString name = rec.value("name").toString();
        bool isMuted = m_mutedRecorders.contains(name);
        rec["muted"] = isMuted;

        filteredCheckedRecorders.append(rec);
    }

    for (const QVariant &v : m_rawErrors) {
        QVariantMap err = v.toMap();
        QString recName = err.value("recorderName").toString();
        if (!m_mutedRecorders.contains(recName)) {
            filteredErrors.append(err);
        }
    }

    bool errorsChangedFlag = (m_errors != filteredErrors);
    m_errors = filteredErrors;

    bool checkedChangedFlag = (m_checkedRecorders != filteredCheckedRecorders);
    m_checkedRecorders = filteredCheckedRecorders;

    bool hadErrors = m_hasErrors;
    m_hasErrors = !m_errors.isEmpty();

    if (errorsChangedFlag) {
        emit errorsChanged();
    }
    if (checkedChangedFlag) {
        emit checkedRecordersChanged();
    }
    if (hadErrors != m_hasErrors) {
        emit hasErrorsChanged();
    }
}

bool NvrStatusManager::isRecorderMuted(const QString &name) const
{
    return m_mutedRecorders.contains(name);
}

void NvrStatusManager::setRecorderMuted(const QString &name, bool muted)
{
    if (muted) {
        m_mutedRecorders.insert(name);
    } else {
        m_mutedRecorders.remove(name);
    }
    saveSettings();
    applyMuting();
}

void NvrStatusManager::loadSettings()
{
    QString path = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    QSettings settings(path, QSettings::IniFormat);
    settings.sync();
    settings.beginGroup("NvrMonitoring");
    m_monitoringEnabled = settings.value("enabled", true).toBool();
    m_checkOffline = settings.value("checkOffline", true).toBool();
    m_checkCpu = settings.value("checkCpu", true).toBool();
    m_checkHw = settings.value("checkHw", true).toBool();
    m_checkHdd = settings.value("checkHdd", true).toBool();
    m_checkUnformatted = settings.value("checkUnformatted", true).toBool();
    m_checkFull = settings.value("checkFull", true).toBool();

    QStringList mutedList = settings.value("mutedRecorders").toStringList();
    m_mutedRecorders = QSet<QString>(mutedList.begin(), mutedList.end());

    settings.endGroup();
}

void NvrStatusManager::saveSettings()
{
    QString path = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    QSettings settings(path, QSettings::IniFormat);
    settings.beginGroup("NvrMonitoring");
    settings.setValue("enabled", m_monitoringEnabled);
    settings.setValue("checkOffline", m_checkOffline);
    settings.setValue("checkCpu", m_checkCpu);
    settings.setValue("checkHw", m_checkHw);
    settings.setValue("checkHdd", m_checkHdd);
    settings.setValue("checkUnformatted", m_checkUnformatted);
    settings.setValue("checkFull", m_checkFull);

    QStringList mutedList;
    for (const QString &name : m_mutedRecorders) {
        mutedList.append(name);
    }
    settings.setValue("mutedRecorders", mutedList);

    settings.endGroup();
    settings.sync();
}

void NvrStatusManager::reloadSettings()
{
    QString path = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    QSettings settings(path, QSettings::IniFormat);
    settings.beginGroup("NvrMonitoring");
    bool newEnabled = settings.value("enabled", true).toBool();
    bool newCheckOffline = settings.value("checkOffline", true).toBool();
    bool newCheckCpu = settings.value("checkCpu", true).toBool();
    bool newCheckHw = settings.value("checkHw", true).toBool();
    bool newCheckHdd = settings.value("checkHdd", true).toBool();
    bool newCheckUnformatted = settings.value("checkUnformatted", true).toBool();
    bool newCheckFull = settings.value("checkFull", true).toBool();

    QStringList mutedList = settings.value("mutedRecorders").toStringList();
    QSet<QString> newMutedRecorders = QSet<QString>(mutedList.begin(), mutedList.end());

    settings.endGroup();

    bool enabledChanged = (m_monitoringEnabled != newEnabled);
    bool checkOfflineChangedFlag = (m_checkOffline != newCheckOffline);
    bool checkCpuChangedFlag = (m_checkCpu != newCheckCpu);
    bool checkHwChangedFlag = (m_checkHw != newCheckHw);
    bool checkHddChangedFlag = (m_checkHdd != newCheckHdd);
    bool checkUnformattedChangedFlag = (m_checkUnformatted != newCheckUnformatted);
    bool checkFullChangedFlag = (m_checkFull != newCheckFull);
    bool mutedChanged = (m_mutedRecorders != newMutedRecorders);

    m_monitoringEnabled = newEnabled;
    m_checkOffline = newCheckOffline;
    m_checkCpu = newCheckCpu;
    m_checkHw = newCheckHw;
    m_checkHdd = newCheckHdd;
    m_checkUnformatted = newCheckUnformatted;
    m_checkFull = newCheckFull;
    m_mutedRecorders = newMutedRecorders;

    if (enabledChanged) {
        emit monitoringEnabledChanged();
    }
    if (checkOfflineChangedFlag) {
        emit checkOfflineChanged();
    }
    if (checkCpuChangedFlag) {
        emit checkCpuChanged();
    }
    if (checkHwChangedFlag) {
        emit checkHwChanged();
    }
    if (checkHddChangedFlag) {
        emit checkHddChanged();
    }
    if (checkUnformattedChangedFlag) {
        emit checkUnformattedChanged();
    }
    if (checkFullChangedFlag) {
        emit checkFullChanged();
    }

    if (enabledChanged) {
        onRecordersChanged();
    } else if (checkOfflineChangedFlag || checkCpuChangedFlag || checkHwChangedFlag ||
               checkHddChangedFlag || checkUnformattedChangedFlag || checkFullChangedFlag || mutedChanged) {
        startCheck();
    }
    if (mutedChanged) {
        applyMuting();
    }
}

// ── NvrStatusWorker Implementation ──────────────────────────────────────

NvrStatusWorker::NvrStatusWorker(const QJsonArray &recorders, const QVariantMap &configs, QObject *parent)
    : QObject(parent)
    , m_recorders(recorders)
    , m_configs(configs)
{
}

static int resolveRecorderSdkPort(const QJsonObject &recorder)
{
    auto parsePortValue = [](const QJsonValue &val) -> int {
        int port = 0;
        if (val.isDouble()) {
            port = val.toInt(0);
        } else if (val.isString()) {
            bool ok = false;
            const int parsed = val.toString().trimmed().toInt(&ok);
            if (ok) {
                port = parsed;
            }
        }
        return (port > 0 && port <= 65535) ? port : 0;
    };

    if (const int sdkPort = parsePortValue(recorder.value(QStringLiteral("sdkPort"))); sdkPort > 0) {
        return sdkPort;
    }
    if (const int legacyPort = parsePortValue(recorder.value(QStringLiteral("port"))); legacyPort > 0) {
        return legacyPort;
    }
    return 8000;
}

void NvrStatusWorker::run()
{
    QVariantList errors;
    QVariantList checkedRecorders;
    QString lastCheckTime = QDateTime::currentDateTime().toString("dd.MM.yyyy hh:mm:ss");

    bool simulateError = QCoreApplication::arguments().contains("--simulate-error");
    if (simulateError) {
        if (m_recorders.isEmpty()) {
            // Mockup simulation with no recorders
            QVariantMap mockRec;
            mockRec["name"] = tr("LNG_00516");
            mockRec["ip"] = "192.168.1.100";
            mockRec["lastCheck"] = lastCheckTime;
            mockRec["hasError"] = true;

            QVariantList recErrors;
            QVariantMap err1;
            err1["target"] = tr("LNG_00515");
            err1["details"] = tr("LNG_00514");
            recErrors.append(err1);

            QVariantMap err2;
            err2["target"] = "";
            err2["details"] = tr("LNG_00513");
            recErrors.append(err2);

            mockRec["errors"] = recErrors;
            checkedRecorders.append(mockRec);

            // Add to global errors as well
            QVariantMap gErr1 = err1;
            gErr1["recorderName"] = mockRec["name"];
            gErr1["recorderIp"] = mockRec["ip"];
            gErr1["type"] = "hdd";
            errors.append(gErr1);

            QVariantMap gErr2 = err2;
            gErr2["recorderName"] = mockRec["name"];
            gErr2["recorderIp"] = mockRec["ip"];
            gErr2["type"] = "offline";
            errors.append(gErr2);
        } else {
            // Simulated error on each configured recorder
            for (int i = 0; i < m_recorders.size(); ++i) {
                QJsonObject recorder = m_recorders[i].toObject();
                QString ip = recorder.value("ip").toString();
                QString name = recorder.value("name").toString();
                if (name.isEmpty()) name = ip;

                QVariantMap rec;
                rec["name"] = name;
                rec["ip"] = ip;
                rec["lastCheck"] = lastCheckTime;
                rec["hasError"] = true;

                QVariantList recErrors;
                QVariantMap err1;
                err1["target"] = tr("LNG_00515");
                err1["details"] = tr("LNG_00514");
                recErrors.append(err1);

                QVariantMap err2;
                err2["target"] = "";
                err2["details"] = tr("LNG_00513");
                recErrors.append(err2);

                rec["errors"] = recErrors;
                checkedRecorders.append(rec);

                QVariantMap gErr1 = err1;
                gErr1["recorderName"] = name;
                gErr1["recorderIp"] = ip;
                gErr1["type"] = "hdd";
                errors.append(gErr1);

                QVariantMap gErr2 = err2;
                gErr2["recorderName"] = name;
                gErr2["recorderIp"] = ip;
                gErr2["type"] = "offline";
                errors.append(gErr2);
            }
        }
        emit finished(errors, checkedRecorders);
        return;
    }

    bool checkOffline = m_configs.value("checkOffline", true).toBool();
    bool checkCpu = m_configs.value("checkCpu", true).toBool();
    bool checkHw = m_configs.value("checkHw", true).toBool();
    bool checkHdd = m_configs.value("checkHdd", true).toBool();
    bool checkUnformatted = m_configs.value("checkUnformatted", true).toBool();
    bool checkFull = m_configs.value("checkFull", true).toBool();

    for (int i = 0; i < m_recorders.size(); ++i) {
        QJsonObject recorder = m_recorders[i].toObject();
        QString ip = recorder.value("ip").toString();
        int port = resolveRecorderSdkPort(recorder);
        QString username = recorder.value("username").toString();
        QString password = recorder.value("password").toString();
        QString name = recorder.value("name").toString();
        if (name.isEmpty()) name = ip;

        QVariantMap rec;
        rec["name"] = name;
        rec["ip"] = ip;
        rec["lastCheck"] = lastCheckTime;
        rec["hasError"] = false;
        QVariantList recErrors;

        // Acquire a safe session (ref-counted when reusing a shared session) so concurrent logoutShared() cannot invalidate it mid-call.
        HikvisionManager *mgr = HikvisionManager::instance();
        HikvisionManager::SessionHandle session = mgr->acquireSession(ip, port, username, password);
        struct SessionReleaser {
            HikvisionManager *manager;
            QString host;
            HikvisionManager::SessionHandle *handle;
            ~SessionReleaser() {
                if (handle->userId >= 0) {
                    manager->releaseSession(host, *handle);
                    *handle = {};
                }
            }
        } releaser{mgr, ip, &session};

        if (session.userId < 0) {
            if (checkOffline) {
                QVariantMap err;
                err["recorderName"] = name;
                err["recorderIp"] = ip;
                err["type"] = "offline";
                err["target"] = "";
                err["details"] = tr("LNG_00512");
                errors.append(err);

                QVariantMap localErr;
                localErr["target"] = "";
                localErr["details"] = err["details"];
                recErrors.append(localErr);
            }
            rec["hasError"] = !recErrors.isEmpty();
            rec["errors"] = recErrors;
            checkedRecorders.append(rec);
            continue;
        }

        // Query status (with one automatic reconnect retry if the cached session went stale)
        NET_DVR_WORKSTATE_V30 workState;
        std::memset(&workState, 0, sizeof(NET_DVR_WORKSTATE_V30));
        BOOL ret = NET_DVR_GetDVRWorkState_V30(session.userId, &workState);
        DWORD workStateErr = 0;
        if (!ret) {
            workStateErr = NET_DVR_GetLastError();
            qWarning() << "[NvrStatus] NET_DVR_GetDVRWorkState_V30 failed for" << name
                       << "(" << ip << ":" << port << ") userId:" << session.userId
                       << "Error:" << workStateErr;

            if (SdkLoginGuard::isStaleSessionError(static_cast<int>(workStateErr))) {
                const LONG staleId = session.userId;
                mgr->invalidateSession(ip, staleId);
                mgr->releaseSession(ip, session);
                session = mgr->acquireSession(ip, port, username, password);
                if (session.userId < 0) {
                    if (checkOffline) {
                        QVariantMap err;
                        err["recorderName"] = name;
                        err["recorderIp"] = ip;
                        err["type"] = "offline";
                        err["target"] = "";
                        err["details"] = tr("LNG_00512");
                        errors.append(err);

                        QVariantMap localErr;
                        localErr["target"] = "";
                        localErr["details"] = err["details"];
                        recErrors.append(localErr);
                    }
                    rec["hasError"] = !recErrors.isEmpty();
                    rec["errors"] = recErrors;
                    checkedRecorders.append(rec);
                    continue;
                }

                std::memset(&workState, 0, sizeof(NET_DVR_WORKSTATE_V30));
                ret = NET_DVR_GetDVRWorkState_V30(session.userId, &workState);
                if (!ret) {
                    workStateErr = NET_DVR_GetLastError();
                    qWarning() << "[NvrStatus] Retry NET_DVR_GetDVRWorkState_V30 failed for" << name
                               << "(" << ip << ":" << port << ") userId:" << session.userId
                               << "Error:" << workStateErr;
                }
            }
        }
        if (!ret) {
            if (checkOffline) {
                QVariantMap err;
                err["recorderName"] = name;
                err["recorderIp"] = ip;
                err["type"] = "offline";
                err["target"] = "";
                err["details"] = tr("LNG_01191").arg(workStateErr);
                errors.append(err);

                QVariantMap localErr;
                localErr["target"] = "";
                localErr["details"] = err["details"];
                recErrors.append(localErr);
            }
            rec["hasError"] = !recErrors.isEmpty();
            rec["errors"] = recErrors;
            checkedRecorders.append(rec);
            continue;
        }

        // Check Device CPU Overload
        if (checkCpu && workState.dwDeviceStatic == 1) {
            QVariantMap err;
            err["recorderName"] = name;
            err["recorderIp"] = ip;
            err["type"] = "cpu";
            err["target"] = "";
            err["details"] = tr("LNG_00510");
            errors.append(err);

            QVariantMap localErr;
            localErr["target"] = "";
            localErr["details"] = err["details"];
            recErrors.append(localErr);
        }

        // Check Device Hardware Error
        if (checkHw && workState.dwDeviceStatic == 2) {
            QVariantMap err;
            err["recorderName"] = name;
            err["recorderIp"] = ip;
            err["type"] = "hw";
            err["target"] = "";
            err["details"] = tr("LNG_00509");
            errors.append(err);

            QVariantMap localErr;
            localErr["target"] = "";
            localErr["details"] = err["details"];
            recErrors.append(localErr);
        }

        // Check Hard Disks
        for (int d = 0; d < MAX_DISKNUM_V30; ++d) {
            NET_DVR_DISKSTATE disk = workState.struHardDiskStatic[d];
            if (disk.dwVolume > 0) {
                QString diskLabel = tr("LNG_00508").arg(d + 1);

                // Disk abnormal/sleep error/can't connect/other exception
                if (checkHdd && (disk.dwHardDiskStatic == 2 || disk.dwHardDiskStatic == 3 || disk.dwHardDiskStatic == 5 || disk.dwHardDiskStatic == 8)) {
                    QVariantMap err;
                    err["recorderName"] = name;
                    err["recorderIp"] = ip;
                    err["type"] = "hdd";
                    err["target"] = diskLabel;
                    err["details"] = tr("LNG_00507");
                    errors.append(err);

                    QVariantMap localErr;
                    localErr["target"] = diskLabel;
                    localErr["details"] = err["details"];
                    recErrors.append(localErr);
                }
                // Disk unformatted
                else if (checkUnformatted && disk.dwHardDiskStatic == 4) {
                    QVariantMap err;
                    err["recorderName"] = name;
                    err["recorderIp"] = ip;
                    err["type"] = "unformatted";
                    err["target"] = diskLabel;
                    err["details"] = tr("LNG_00506");
                    errors.append(err);

                    QVariantMap localErr;
                    localErr["target"] = diskLabel;
                    localErr["details"] = err["details"];
                    recErrors.append(localErr);
                }
                // Disk full (non-looping coverage)
                else if (checkFull && disk.dwHardDiskStatic == 7) {
                    QVariantMap err;
                    err["recorderName"] = name;
                    err["recorderIp"] = ip;
                    err["type"] = "full";
                    err["target"] = diskLabel;
                    err["details"] = tr("LNG_00505");
                    errors.append(err);

                    QVariantMap localErr;
                    localErr["target"] = diskLabel;
                    localErr["details"] = err["details"];
                    recErrors.append(localErr);
                }
            }
        }

        rec["hasError"] = !recErrors.isEmpty();
        rec["errors"] = recErrors;
        checkedRecorders.append(rec);
    }

    emit finished(errors, checkedRecorders);
}
