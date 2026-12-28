// SPDX-FileCopyrightText: 2025-2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>
// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include <QJsonObject>
#include <QUrl>
#include <qqmlregistration.h>

class RatingList : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("")

public:
    enum class Format {
        Unknown,
        International,
        Andalusia,
        Catalonia,
    };
    Q_ENUM(Format);

    explicit RatingList() = default;

    explicit RatingList(QString name);

    [[nodiscard]] int id() const;

    [[nodiscard]] RatingList::Format format() const;

    [[nodiscard]] QString name() const;

    [[nodiscard]] QString url() const;

    [[nodiscard]] QDateTime lastModified() const;

    QJsonObject &extra();

    [[nodiscard]] QByteArray extraString() const;

    static QList<RatingList::Format> availableFormats();

    static QString formatString(RatingList::Format format);

    static bool isSupportedUrl(const QString &location);

public Q_SLOTS:
    void setId(int id);

    void setFormat(RatingList::Format format);

    void setName(const QString &name);

    void setUrl(const QString &url);

    void setLastModified(const QDateTime &lastModified);

    void setExtra(const QByteArray &extra);

private:
    int m_id{};
    QString m_name;
    QString m_url;
    QDateTime m_lastModified;
    QJsonObject m_extra;
};
