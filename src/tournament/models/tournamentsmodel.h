// SPDX-FileCopyrightText: 2025 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>
// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include <QAbstractListModel>
#include <qqmlregistration.h>

class Event;
class Tournament;

class TournamentsModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("")

    Q_PROPERTY(Event *event READ getEvent WRITE setEvent NOTIFY eventChanged)

public:
    enum Roles {
        ShortName = Qt::UserRole,
    };
    Q_ENUM(Roles);

    explicit TournamentsModel(QObject *parent = nullptr);

    Event *getEvent();

    [[nodiscard]] int rowCount(const QModelIndex &parent = {}) const override;
    [[nodiscard]] QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    [[nodiscard]] QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE Tournament *addTournament(const QString &name, int numberOfRounds);

public Q_SLOTS:
    void setEvent(Event *event);

Q_SIGNALS:
    void eventChanged();

    void tournamentAdded();

private:
    Event *m_event = nullptr;
};
