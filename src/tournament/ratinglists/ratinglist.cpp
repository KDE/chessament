// SPDX-FileCopyrightText: 2025-2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>
// SPDX-License-Identifier: GPL-3.0-or-later

#include "ratinglist.h"

#include <KLocalizedString>

using namespace Qt::StringLiterals;

RatingList::RatingList(QString name)
    : m_name(std::move(name))
{
}

int RatingList::id() const
{
    return m_id;
}

void RatingList::setId(int id)
{
    m_id = id;
}

RatingList::Format RatingList::format() const
{
    return RatingList::Format(m_extra["format"_L1].toInt());
}

void RatingList::setFormat(RatingList::Format format)
{
    m_extra["format"_L1] = std::to_underlying(format);
}

QString RatingList::name() const
{
    return m_name;
}

void RatingList::setName(const QString &name)
{
    m_name = name;
}

QString RatingList::url() const
{
    return m_url;
}

void RatingList::setUrl(const QString &url)
{
    m_url = url;
}

QDateTime RatingList::lastModified() const
{
    return m_lastModified;
}

void RatingList::setLastModified(const QDateTime &lastModified)
{
    m_lastModified = lastModified;
}

QJsonObject &RatingList::extra()
{
    return m_extra;
}

QByteArray RatingList::extraString() const
{
    const auto doc = QJsonDocument{m_extra};
    return doc.toJson(QJsonDocument::JsonFormat::Compact);
}

void RatingList::setExtra(const QByteArray &extra)
{
    const auto doc = QJsonDocument::fromJson(extra);

    Q_ASSERT(doc.isObject());

    m_extra = doc.object();
}

QList<RatingList::Format> RatingList::availableFormats()
{
    return {
        RatingList::Format::International,
        RatingList::Format::Andalusia,
        RatingList::Format::Catalonia,
    };
}

QString RatingList::formatString(RatingList::Format format)
{
    switch (format) {
    case RatingList::Format::International:
        return i18nc("@item:inlistbox", "International Chess Federation");
    case RatingList::Format::Andalusia:
        return i18nc("@item:inlistbox", "Andalusian Chess Federation");
    case RatingList::Format::Catalonia:
        return i18nc("@item:inlistbox", "Catalan Chess Federation");
    default:
        return {};
    }
}

bool RatingList::isSupportedUrl(const QString &location)
{
    const auto url = QUrl::fromUserInput(location);

    if (!url.isValid()) {
        return false;
    }
    if (url.scheme() != u"file"_s && url.scheme() != u"https"_s) {
        return false;
    }

    return true;
}

#include "moc_ratinglist.cpp"
