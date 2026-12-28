sub init()
    m.bg = m.top.findNode("bg")
    m.accentBar = m.top.findNode("accentBar")
    m.title = m.top.findNode("title")
end sub

sub onContentChange()
    content = m.top.itemContent
    if content = invalid then return
    m.title.text = content.title
    updateVisual()
end sub

sub onFocusChange()
    updateVisual()
end sub

sub updateVisual()
    focused = m.top.itemHasFocus
    isSelected = false
    if m.top.itemContent <> invalid and m.top.itemContent.hasField("isSelected")
        isSelected = m.top.itemContent.isSelected
    end if

    if focused
        m.bg.color = "#12A0E7EE"
        m.accentBar.visible = true
        m.accentBar.color = "#FFFFFFFF"
        m.title.color = "#FFFFFFFF"
    else if isSelected
        m.bg.color = "#16354EE6"
        m.accentBar.visible = true
        m.accentBar.color = "#12A0E7FF"
        m.title.color = "#4FD1FFFF"
    else
        m.bg.color = "#101E2BCC"
        m.accentBar.visible = false
        m.title.color = "#C8D8E8FF"
    end if
end sub
