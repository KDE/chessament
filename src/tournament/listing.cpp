// SPDX-FileCopyrightText: 2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>
// SPDX-License-Identifier: GPL-3.0-or-later

#include "listing.h"

#include <KLocalizedString>
#include <QJsonArray>

#include "utils.h"

using namespace Qt::StringLiterals;

ListingColumn::ListingColumn(QString id)
    : m_id(std::move(id))
{
}

QString ListingColumn::name() const
{
    // Players
    if (m_id == "starting_rank"_L1) {
        return i18nc("@title:column Player's Starting Rank", "Starting Rank");
    }
    if (m_id == "title"_L1) {
        return i18nc("@title:column Player Title", "Title");
    }
    if (m_id == "name"_L1) {
        return i18nc("@title:column Player Name", "Name");
    }
    if (m_id == "rating"_L1) {
        return i18nc("@title:column Player Rating", "Rating");
    }
    if (m_id == "national_rating"_L1) {
        return i18nc("@title:column Player National Rating", "National Rating");
    }
    if (m_id == "player_id"_L1) {
        return i18nc("@title:column", "Player ID");
    }
    if (m_id == "national_id"_L1) {
        return i18nc("@title:column Player National ID", "National ID");
    }
    if (m_id == "birth_date"_L1) {
        return i18nc("@title:column", "Birth date");
    }
    if (m_id == "federation"_L1) {
        return i18nc("@title:column Player Federation", "Federation");
    }
    if (m_id == "origin"_L1) {
        return i18nc("@title:column Player Origin", "Origin");
    }
    if (m_id == "gender"_L1) {
        return i18nc("@title:column Player Gender", "Gender");
    }

    // Pairings
    if (m_id == "board"_L1) {
        return i18nc("@title:column Board Number", "Board");
    }
    if (m_id == "white_starting_rank"_L1) {
        return i18nc("@title:column Player's Starting Rank", "Starting Rank");
    }
    if (m_id == "white_name"_L1) {
        return i18nc("@title:column Name of the White Player", "White Player");
    }
    if (m_id == "result"_L1) {
        return i18nc("@title:column Game Result", "Result");
    }
    if (m_id == "black_name"_L1) {
        return i18nc("@title:column Name of the Black Player", "Black Player");
    }
    if (m_id == "black_starting_rank"_L1) {
        return i18nc("@title:column Player's Starting Rank", "Starting Rank");
    }

    // Standings
    if (m_id == "rank"_L1) {
        return i18nc("@title:column Player Ranking", "Rank");
    }

    return {};
}

ListingColumn ListingColumn::fromJson(const QJsonObject &obj)
{
    ListingColumn result;
    result.m_id = obj["id"_L1].toString();
    result.m_show = obj["show"_L1].toBool(true);
    return result;
}

QString Listing::id() const
{
    return m_json.value("id"_L1).toString();
}

void Listing::setId(const QString &id)
{
    if (this->id() == id) {
        return;
    }
    m_json["id"_L1] = id;
    Q_EMIT idChanged();
}

QString Listing::name() const
{
    const auto id = this->id();

    if (id == "players"_L1) {
        return i18n("Players");
    }
    if (id == "pairings"_L1) {
        return i18n("Pairings");
    }
    if (id == "standings"_L1) {
        return i18n("Standings");
    }

    return m_json["name"_L1].toString();
}

QList<ListingColumn> Listing::columns()
{
    QList<ListingColumn> result;

    auto columns = m_json["columns"_L1].toArray();
    result.reserve(columns.size());

    for (const auto column : columns) {
        result.push_back(ListingColumn::fromJson(column.toObject()));
    }

    return result;
}

void Listing::setColumnProperty(int row, const QString &name, const QVariant &value)
{
    Q_ASSERT(row >= 0);

    auto array = m_json["columns"_L1];
    Q_ASSERT(array.isArray());

    auto columns = array.toArray();
    Q_ASSERT(row < columns.size());

    auto json = columns[row].toObject();
    json[name] = QJsonValue::fromVariant(value);
    columns[row] = json;

    array = columns;
}

QJsonObject Listing::toJson() const
{
    return m_json;
}

std::unique_ptr<Listing> Listing::fromJson(const QJsonObject &obj)
{
    auto listing = std::make_unique<Listing>();
    listing->m_json = obj;
    return listing;
}

int Listings::size() const
{
    const auto value = m_json["listings"_L1];
    if (!value.isArray()) {
        return 0;
    }

    return static_cast<int>(value.toArray().size());
}

std::unique_ptr<Listing> Listings::at(int index) const
{
    Q_ASSERT(index >= 0);

    const auto listings = m_json["listings"_L1].toArray();
    Q_ASSERT(index < listings.size());

    return Listing::fromJson(listings[index].toObject());
}

void Listings::setListing(int index, std::unique_ptr<Listing> listing)
{
    Q_ASSERT(index >= 0);

    auto value = m_json["listings"_L1];
    Q_ASSERT(value.isArray());

    auto listings = value.toArray();
    Q_ASSERT(index < listings.size());

    auto json = listings[index].toObject();
    Utils::updateObject(&json, listing->toJson());
    listings[index] = json;

    value = listings;
}

QJsonObject Listings::toJson() const
{
    return m_json;
}

Listings Listings::fromJson(const QJsonObject &json)
{
    Listings listings;
    listings.m_json = json;
    return listings;
}

Listings Listings::defaultListings()
{
    Listings listings;

    listings.m_json = QJsonObject{
        {
            "listings"_L1,
            QJsonArray{{
                QJsonObject{
                    {"id"_L1, "players"_L1},
                    {
                        "columns"_L1,
                        QJsonArray{
                            {
                                QJsonObject{{"id"_L1, "starting_rank"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "title"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "name"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "rating"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "national_rating"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "player_id"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "national_id"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "federation"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "origin"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "gender"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "birth_date"_L1}, {"show"_L1, false}},
                            },
                        },
                    },
                },
                QJsonObject{
                    {"id"_L1, "pairings"_L1},
                    {
                        "columns"_L1,
                        QJsonArray{
                            {
                                QJsonObject{{"id"_L1, "board"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "white_starting_rank"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "white_name"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "result"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "black_name"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "black_starting_rank"_L1}},
                            },
                        },
                    },
                },
                QJsonObject{
                    {"id"_L1, "standings"_L1},
                    {
                        "columns"_L1,
                        QJsonArray{
                            {
                                QJsonObject{{"id"_L1, "rank"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "starting_rank"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "title"_L1}},
                            },
                            {
                                QJsonObject{{"id"_L1, "name"_L1}},
                            },
                        },
                    },
                },
            }},
        },
    };

    return listings;
}
