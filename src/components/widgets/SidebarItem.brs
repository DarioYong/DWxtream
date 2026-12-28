sub init()
    m.bg = m.top.findNode("bg")
    m.accentBar = m.top.findNode("accentBar")
    m.icon = m.top.findNode("icon")
    m.title = m.top.findNode("title")
end sub

sub onContentChange()
    content = m.top.itemContent
    if content = invalid then return
    m.title.text = content.title
    if content.HDPosterUrl <> invalid and content.HDPosterUrl <> ""
        m.icon.uri = content.HDPosterUrl
    end if
    updateVisualState()
end sub

sub onFocusChange()
    updateVisualState()
end sub

sub updateVisualState()
    focused = m.top.itemHasFocus
    isActive = false
    if m.top.itemContent <> invalid and m.top.itemContent.hasField("isActive")
        isActive = m.top.itemContent.isActive
    end if

    if focused
        m.bg.color = "#12A0E7EE"
        m.accentBar.visible = true
        m.accentBar.color = "#FFFFFF"
        m.icon.blendColor = "#FFFFFFFF"
        m.title.color = "#FFFFFFFF"
    else if isActive
        m.bg.color = "#12A0E72E"
        m.accentBar.visible = true
        m.accentBar.color = "#12A0E7FF"
        m.icon.blendColor = "#4FD1FFFF"
        m.title.color = "#4FD1FFFF"
    else
        m.bg.color = "#00000000"
        m.accentBar.visible = false
        m.icon.blendColor = "#9AB4C8FF"
        m.title.color = "#C5D6E6FF"
    end if
end sub
