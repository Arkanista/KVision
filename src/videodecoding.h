#ifndef VIDEODECODING_H
#define VIDEODECODING_H

#include <QObject>
#include <QProcess>
#include <QString>
#include <QStringList>

class VideoDecoding : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QStringList graphicsCards READ graphicsCards CONSTANT)
    Q_PROPERTY(bool checked READ checked NOTIFY checkedChanged)
    Q_PROPERTY(bool checking READ checking NOTIFY checkingChanged)
    Q_PROPERTY(bool probeCrashed READ probeCrashed NOTIFY checkedChanged)
    Q_PROPERTY(bool isSandboxed READ isSandboxed CONSTANT)
    Q_PROPERTY(QString hardwareDecoder READ hardwareDecoder NOTIFY checkedChanged)
    Q_PROPERTY(int activeHwDecoders READ activeHwDecoders NOTIFY statsChanged)
    Q_PROPERTY(int maxHwDecoders READ maxHwDecoders WRITE setMaxHwDecoders NOTIFY statsChanged)
    Q_PROPERTY(bool vramGuardActive READ vramGuardActive NOTIFY statsChanged)

public:
    explicit VideoDecoding(QObject *parent = nullptr);
    ~VideoDecoding() override;

    QStringList graphicsCards() const { return m_graphicsCards; }
    bool checked() const { return m_checked; }
    bool checking() const { return m_checking; }
    bool probeCrashed() const { return m_probeCrashed; }
    bool isSandboxed() const { return m_isSandboxed; }
    QString hardwareDecoder() const { return m_hardwareDecoder; }
    int activeHwDecoders() const;
    int maxHwDecoders() const;
    void setMaxHwDecoders(int maxDecoders);
    bool vramGuardActive() const;

    Q_INVOKABLE void check();
    Q_INVOKABLE QString activity() const;
    Q_INVOKABLE void refreshStats();
    Q_INVOKABLE bool canAllocateGpuSlot(bool priority = false) const;

signals:
    void checkedChanged();
    void checkingChanged();
    void statsChanged();

private:
    void finishProbe(const QString &decoderName, bool crashed);

    QStringList m_graphicsCards;
    QString m_hardwareDecoder;
    QProcess *m_probeProcess = nullptr;
    bool m_checked = false;
    bool m_checking = false;
    bool m_probeCrashed = false;
    bool m_isSandboxed = false;
};

#endif // VIDEODECODING_H
