// SPDX-FileCopyrightText: 2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>
// SPDX-License-Identifier: GPL-3.0-or-later

#include "listingsmodel.h"

#include "tournament/tournament.h"

ListingsModel::ListingsModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

Tournament *ListingsModel::tournament()
{
    return m_tournament;
}

void ListingsModel::setTournament(Tournament *tournament)
{
    if (m_tournament == tournament) {
        return;
    }

    beginResetModel();
    m_tournament = tournament;
    endResetModel();

    Q_EMIT tournamentChanged();
}

int ListingsModel::rowCount(const QModelIndex &parent) const
{
    Q_UNUSED(parent);

    return m_tournament->listings().size();
}

QVariant ListingsModel::data(const QModelIndex &index, int role) const
{
    Q_ASSERT(checkIndex(index, CheckIndexOption::IndexIsValid | CheckIndexOption::ParentIsInvalid));

    auto listing = m_tournament->listings().at(index.row());

    switch (role) {
    case ListingsModel::Roles::Listing:
        return QVariant::fromValue(listing.release());
    case ListingsModel::Roles::Name:
        return listing->name();
    }

    return {};
}

bool ListingsModel::setData(const QModelIndex &index, const QVariant &value, int role)
{
    Q_ASSERT(checkIndex(index, CheckIndexOption::IndexIsValid | CheckIndexOption::ParentIsInvalid));

    switch (role) {
    case ListingsModel::Roles::Name: {
        break;
    }
    default:
        return false;
    }

    Q_EMIT dataChanged(this->index(index.row()), this->index(index.row()));

    return true;
}

void ListingsModel::setColumnProperty(int listingRow, int columnRow, const QString &name, const QVariant &value)
{
    auto listing = m_tournament->listings().at(listingRow);

    listing->setColumnProperty(columnRow, name, value);

    m_tournament->listings().setListing(listingRow, std::move(listing));
    m_tournament->saveListings();

    Q_EMIT dataChanged(this->index(listingRow), this->index(listingRow));
}

QHash<int, QByteArray> ListingsModel::roleNames() const
{
    return {
        {Roles::Listing, "listing"},
        {Roles::Name, "name"},
    };
}

#include "moc_listingsmodel.cpp"
