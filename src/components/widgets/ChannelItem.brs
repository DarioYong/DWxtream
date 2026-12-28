sub init()
    m.bg = m.top.findNode("bg")
    m.accentBar = m.top.findNode("accentBar")
    m.numLabel = m.top.findNode("numLabel")
    m.logo = m.top.findNode("logo")
    m.title = m.top.findNode("title")
    m.favIcon = m.top.findNode("favIcon")
end sub

sub onContentChange()
    content = m.top.itemContent
    if content = invalid then return

    m.title.text = content.title
    if content.hasField("num")
        m.numLabel.text = content.num
    else
        m.numLabel.text = ""
    end if

    if content.HDPosterUrl <> invalid and content.HDPosterUrl <> ""
        m.logo.uri = content.HDPosterUrl
    else
        m.logo.uri = "pkg:/images/placeholder_channel.png"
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
        m.bg.color = "#12A0E7EE"
        m.accentBar.visible = true
        m.numLabel.color = "#FFFFFFFF"
        m.title.color = "#FFFFFFFF"
    else
        m.bg.color = "#112130CC"
        m.accentBar.visible = false
        m.numLabel.color = "#7FA3BEFF"
        m.title.color = "#E6F0F8FF"
    end if
end sub
