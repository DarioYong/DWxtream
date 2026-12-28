sub init()
    m.border = m.top.findNode("border")
    m.poster = m.top.findNode("poster")
    m.ratingBg = m.top.findNode("ratingBg")
    m.ratingLabel = m.top.findNode("ratingLabel")
    m.favIcon = m.top.findNode("favIcon")
    m.titleBg = m.top.findNode("titleBg")
    m.title = m.top.findNode("title")
end sub

sub onContentChange()
    content = m.top.itemContent
    if content = invalid then return

    m.title.text = content.title

    if content.HDPosterUrl <> invalid and content.HDPosterUrl <> ""
        m.poster.uri = content.HDPosterUrl
    else
        m.poster.uri = "pkg:/images/placeholder_poster.png"
    end if

    rating = ""
    if content.hasField("rating")
        rating = content.rating
    end if
    if rating <> "" and rating <> "0"
        m.ratingBg.visible = true
        m.ratingLabel.visible = true
        m.ratingLabel.text = Left(rating, 4)
    else
        m.ratingBg.visible = false
        m.ratingLabel.visible = false
    end if

    if content.hasField("isFavorite")
        m.favIcon.visible = content.isFavorite
    else
        m.favIcon.visible = false
    end if

    onFocusChange()
end sub

sub onFocusChange()
    if m.top.itemHasFocus
        m.border.color = "#4FD1FFFF"
        m.titleBg.color = "#12A0E7EE"
        m.title.color = "#FFFFFFFF"
    else
        m.border.color = "#1B3246FF"
        m.titleBg.color = "#0B1620F0"
        m.title.color = "#DCE8F3FF"
    end if
end sub
