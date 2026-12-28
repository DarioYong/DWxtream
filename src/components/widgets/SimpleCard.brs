sub init()
    m.border = m.top.findNode("border")
    m.bg = m.top.findNode("bg")
    m.thumb = m.top.findNode("thumb")
    m.badgeBg = m.top.findNode("badgeBg")
    m.badge = m.top.findNode("badge")
    m.title = m.top.findNode("title")
end sub

sub onContentChange()
    content = m.top.itemContent
    if content = invalid then return

    m.title.text = content.title
    mediaType = "live"
    if content.hasField("mediaType") then mediaType = content.mediaType

    if mediaType = "live"
        m.badge.text = "TV EN VIVO"
        m.badgeBg.color = "#12A0E744"
        m.badge.color = "#4FD1FFFF"
        m.thumb.failedBitmapUri = "pkg:/images/placeholder_channel.png"
    else if mediaType = "vod"
        m.badge.text = "PELICULA"
        m.badgeBg.color = "#8B5CF644"
        m.badge.color = "#C4B5FDFF"
        m.thumb.failedBitmapUri = "pkg:/images/placeholder_poster.png"
    else if mediaType = "series"
        m.badge.text = "SERIE"
        m.badgeBg.color = "#10B98144"
        m.badge.color = "#6EE7B7FF"
        m.thumb.failedBitmapUri = "pkg:/images/placeholder_poster.png"
    else
        m.badge.text = "ACCESO"
        m.badgeBg.color = "#12A0E744"
        m.badge.color = "#4FD1FFFF"
    end if

    if content.HDPosterUrl <> invalid and content.HDPosterUrl <> ""
        m.thumb.uri = content.HDPosterUrl
    else
        if mediaType = "live"
            m.thumb.uri = "pkg:/images/placeholder_channel.png"
        else
            m.thumb.uri = "pkg:/images/placeholder_poster.png"
        end if
    end if

    onFocusChange()
end sub

sub onFocusChange()
    if m.top.itemHasFocus
        m.border.color = "#4FD1FFFF"
        m.bg.color = "#12A0E7DD"
        m.title.color = "#FFFFFFFF"
    else
        m.border.color = "#1B3246FF"
        m.bg.color = "#10202EE8"
        m.title.color = "#E8F1F8FF"
    end if
end sub
