// SPDX-FileCopyrightText: 2025 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>
// SPDX-License-Identifier: GPL-3.0-or-later

#include "ratinglistmodel.h"

#include <KLocalizedString>
#include <QCoroFuture>
#include <QtConcurrentRun>

#include "ratinglists/ratinglistsmanager.h"

RatingListModel::RatingListModel(QObject *parent)
    : QAbstractListModel(parent)
{
    m_lists = RatingListsManager::lists();
}

int RatingListModel::rowCount(const QModelIndex &parent) const
{
    Q_UNUSED(parent);

    return static_cast<int>(m_lists.size());
}

QVariant RatingListModel::data(const QModelIndex &index, int role) const
{
    Q_ASSERT(checkIndex(index, CheckIndexOption::IndexIsValid | CheckIndexOption::ParentIsInvalid));

    const auto list = m_lists.at(index.row()).get();

    switch (role) {
    case Qt::DisplayRole:
        return list->name();
    case RatingListModel::RatingListRole::ListIDRole:
        return list->id();
    case RatingListModel::RatingListRole::Description:
        if (list->format() != RatingList::Format::Unknown) {
            const auto locale = QLocale{};
            const auto lastModified = locale.toString(list->lastModified(), locale.dateTimeFormat(QLocale::FormatType::ShortFormat));
            return i18nc("@info %2 is a date and time", "%1 · Last updated: %2", RatingList::formatString(list->format()), lastModified);
        }
    }

    return {};
}

QHash<int, QByteArray> RatingListModel::roleNames() const
{
    return {
        {Qt::DisplayRole, "name"},
        {RatingListModel::RatingListRole::ListIDRole, "listId"},
        {RatingListModel::RatingListRole::Description, "description"},
    };
}

QString RatingListModel::status() const
{
    return m_status;
}

void RatingListModel::setStatus(const QString &status)
{
    m_status = status;
    Q_EMIT statusChanged();
}

QCoro::QmlTask RatingListModel::importRatingList(RatingList::Format format, const QString &name, const QString &url)
{
    return importRatingListImpl(format, name, url);
}

QCoro::Task<QString> RatingListModel::importRatingListImpl(RatingList::Format format, const QString &name, const QString &url)
{
    setStatus({});

    const auto listUrl = QUrl::fromUserInput(url);

    connect(&RatingListsManager::instance(), &RatingListsManager::statusChanged, this, [this](const QString &status) {
        setStatus(status);
    });

    const auto list = co_await RatingListsManager::instance().import(format, name, listUrl);

    if (!list) {
        co_return list.error();
    }

    beginInsertRows({}, rowCount(), rowCount());
    m_lists.push_back(std::unique_ptr<RatingList>(list.value()));
    endInsertRows();

    co_return {};
}

QCoro::QmlTask RatingListModel::deleteList(int row)
{
    return remove(row);
}

QCoro::Task<> RatingListModel::remove(int row)
{
    const auto list = m_lists.at(row).get();
    const auto id = list->id();

    co_await QtConcurrent::run([id]() {
        RatingListsManager::remove(id);
    });

    beginRemoveRows({}, row, row);
    m_lists.erase(m_lists.begin() + row);
    endRemoveRows();
}

bool RatingListModel::isSupportedUrl(const QString &location)
{
    return RatingList::isSupportedUrl(location);
}

QList<RatingList::Format> RatingListModel::availableFormats()
{
    return RatingList::availableFormats();
}

QString RatingListModel::formatString(RatingList::Format format)
{
    return RatingList::formatString(format);
}

#include "moc_ratinglistmodel.cpp"
