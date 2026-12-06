// SPDX-FileCopyrightText: 2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>
// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include <QJsonObject>
#include <QObject>
#include <qqmlregistration.h>

struct ListingColumn {
    Q_GADGET

    Q_PROPERTY(QString id MEMBER m_id)
    Q_PROPERTY(QString name READ name CONSTANT)
    Q_PROPERTY(bool show MEMBER m_show)

public:
    explicit ListingColumn() = default;

    explicit ListingColumn(QString id);

    [[nodiscard]] QString name() const;

    static ListingColumn fromJson(const QJsonObject &obj);

private:
    QString m_id;
    bool m_show{true};
};

/*!
 * \class Listing
 * \inmodule libtournament
 * \inheaderfile tournament/listing.h
 */
class Listing : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("")

    Q_PROPERTY(QString name READ name CONSTANT)
    Q_PROPERTY(QList<ListingColumn> columns READ columns CONSTANT)

public:
    explicit Listing() = default;

    [[nodiscard]] QString id() const;

    [[nodiscard]] QString name() const;

    QList<ListingColumn> columns();

    void setColumnProperty(int row, const QString &name, const QVariant &value);

    [[nodiscard]] QJsonObject toJson() const;

    static std::unique_ptr<Listing> fromJson(const QJsonObject &obj);

public Q_SLOTS:
    void setId(const QString &id);

Q_SIGNALS:
    void idChanged();

private:
    QJsonObject m_json;
};

struct Listings {
    [[nodiscard]] int size() const;

    [[nodiscard]] std::unique_ptr<Listing> at(int index) const;

    void setListing(int index, std::unique_ptr<Listing> listing);

    [[nodiscard]] QJsonObject toJson() const;

    static Listings fromJson(const QJsonObject &json);

    static Listings defaultListings();

private:
    QJsonObject m_json;
};
