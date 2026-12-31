// SPDX-FileCopyrightText: 2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>
// SPDX-License-Identifier: GPL-3.0-or-later

#include "tournamentsmodel.h"

#include "event.h"

TournamentsModel::TournamentsModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

Event *TournamentsModel::getEvent()
{
    return m_event;
}

void TournamentsModel::setEvent(Event *event)
{
    if (m_event == event) {
        return;
    }

    beginResetModel();
    m_event = event;
    endResetModel();

    Q_EMIT eventChanged();
}

int TournamentsModel::rowCount(const QModelIndex &parent) const
{
    Q_UNUSED(parent);

    if (m_event == nullptr) {
        return 0;
    }

    return static_cast<int>(m_event->numberOfTournaments());
}

QVariant TournamentsModel::data(const QModelIndex &index, int role) const
{
    Q_ASSERT(checkIndex(index, CheckIndexOption::IndexIsValid | CheckIndexOption::ParentIsInvalid));

    const auto tournament = m_event->tournament(index.row());

    switch (role) {
    case TournamentsModel::Roles::ShortName:
        return tournament->name();
    }

    return {};
}

QHash<int, QByteArray> TournamentsModel::roleNames() const
{
    return {
        {TournamentsModel::Roles::ShortName, "shortName"},
    };
}

Tournament *TournamentsModel::addTournament(const QString &name, int numberOfRounds)
{
    beginInsertRows({}, rowCount(), rowCount());

    auto tournament = m_event->createTournament();
    if (!tournament) {
        qWarning() << tournament.error();
        return nullptr;
    }

    (*tournament)->setName(name);
    (*tournament)->setNumberOfRounds(numberOfRounds);

    endInsertRows();

    Q_EMIT tournamentAdded();

    return *tournament;
}

#include "moc_tournamentsmodel.cpp"
